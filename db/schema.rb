# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_06_20_115022) do
  create_table "weather_forecasts", force: :cascade do |t|
    t.string "zip_code", null: false
    t.float "current_temperature", null: false
    t.float "high_temperature"
    t.float "low_temperature"
    t.json "forecast_data", null: false
    t.datetime "retrieved_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_weather_forecasts_on_created_at"
    t.index ["zip_code", "created_at"], name: "index_weather_forecasts_on_zip_code_and_created_at"
    t.index ["zip_code"], name: "index_weather_forecasts_on_zip_code"
  end
end
