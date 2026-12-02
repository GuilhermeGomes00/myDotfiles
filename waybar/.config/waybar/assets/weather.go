package main

import (
	"encoding/json"
	"fmt"
	"io"
	"math"
	"net/http"
	"os"
	"strings"
	"time"
)

// Coordenadas de Americana (SP), conforme a Prefeitura Municipal.
const weatherURL = "https://api.open-meteo.com/v1/forecast?latitude=-22.739167&longitude=-47.331389&current=temperature_2m,weather_code,is_day&temperature_unit=celsius&timezone=America%2FSao_Paulo"

type currentWeather struct {
	Temperature float64 `json:"temperature_2m"`
	WeatherCode int     `json:"weather_code"`
	IsDay       int     `json:"is_day"`
	Time        string  `json:"time"`
}

type apiResponse struct {
	Current *currentWeather `json:"current"`
	Error   bool            `json:"error"`
	Reason  string          `json:"reason"`
}

type waybarOutput struct {
	Text    string `json:"text"`
	Tooltip string `json:"tooltip"`
	Class   string `json:"class"`
}

func condition(code, isDay int) (icon, description, class string) {
	switch code {
	case 0:
		if isDay == 1 {
			return "☀️", "Céu limpo", "clear"
		}
		return "🌙", "Céu limpo", "clear"
	case 1:
		if isDay == 1 {
			return "🌤️", "Predominantemente limpo", "clear"
		}
		return "🌙", "Predominantemente limpo", "clear"
	case 2:
		return "⛅", "Parcialmente nublado", "cloudy"
	case 3:
		return "☁️", "Nublado", "cloudy"
	case 45, 48:
		return "🌫️", "Neblina", "fog"
	case 51, 53, 55, 56, 57:
		return "🌦️", "Garoa", "rain"
	case 61, 63, 65, 66, 67:
		return "🌧️", "Chuva", "rain"
	case 71, 73, 75, 77, 85, 86:
		return "❄️", "Neve", "snow"
	case 80, 81, 82:
		return "🌦️", "Pancadas de chuva", "rain"
	case 95, 96, 97, 99:
		return "⛈️", "Trovoadas", "storm"
	default:
		return "🌡️", "Condição indisponível", "unknown"
	}
}

func fetchWeather() (waybarOutput, error) {
	client := http.Client{Timeout: 10 * time.Second}
	resp, err := client.Get(weatherURL)
	if err != nil {
		return waybarOutput{}, err
	}
	defer resp.Body.Close()

	if resp.StatusCode != http.StatusOK {
		return waybarOutput{}, fmt.Errorf("HTTP %d", resp.StatusCode)
	}

	var data apiResponse
	if err := json.NewDecoder(io.LimitReader(resp.Body, 1<<20)).Decode(&data); err != nil {
		return waybarOutput{}, err
	}
	if data.Error {
		return waybarOutput{}, fmt.Errorf("API: %s", data.Reason)
	}
	if data.Current == nil || math.IsNaN(data.Current.Temperature) || math.IsInf(data.Current.Temperature, 0) {
		return waybarOutput{}, fmt.Errorf("resposta sem temperatura válida")
	}

	icon, desc, class := condition(data.Current.WeatherCode, data.Current.IsDay)
	timeLabel := strings.Replace(data.Current.Time, "T", " ", 1)
	return waybarOutput{
		Text:    fmt.Sprintf("%s %.0f°C", icon, data.Current.Temperature),
		Tooltip: fmt.Sprintf("Americana, SP\n%s\nTemperatura: %.1f°C\nHorário da medição: %s\nFonte: Open-Meteo", desc, data.Current.Temperature, timeLabel),
		Class:   class,
	}, nil
}

func main() {
	output, err := fetchWeather()
	if err != nil {
		fmt.Fprintln(os.Stderr, "waybar-weather:", err)
		output = waybarOutput{
			Text:    "🌡️ --°C",
			Tooltip: "Americana, SP\nNão foi possível obter a temperatura.\nNova tentativa em 5 minutos.",
			Class:   "offline",
		}
	}

	if err := json.NewEncoder(os.Stdout).Encode(output); err != nil {
		fmt.Fprintln(os.Stderr, "waybar-weather:", err)
		os.Exit(1)
	}
}
