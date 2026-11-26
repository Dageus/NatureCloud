package main

func main() {
    r := gin.Default()
    r.POST("/route", handleRoute)
    r.Run(":8080")
}
