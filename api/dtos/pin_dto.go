package dtos

import "github.com/google/uuid"
import "time"

type CreatePinRequest struct {
	Emoji      string  `json:"emoji"`
	Note       string  `json:"note"`
	Longitude  float64 `json:"longitude"`
	Latitude   float64 `json:"latitude"`
	Visibility string  `json:"visibility"`
}

type Pin struct {
	ID         uuid.UUID `json:"id"`
	UserID     uuid.UUID `json:"user_id"`
	Emoji      string    `json:"emoji"`
	Note       *string   `json:"note"`
	Longitude  float64   `json:"longitude"`
	Latitude   float64   `json:"latitude"`
	Visibility string    `json:"visibility"`
	TimePlaced time.Time `json:"timePlaced"`
}

type GetPinListResponse struct {
	Pins []Pin `json:"pins"`
}
