package cmd

func handleRoute(c *gin.Context) {
    payload := parsePayload(c)

    complexity := predictComplexity(payload)

    if complexity > threshold {
        forwardToEC2(payload)
    } else {
        invokeLambda(payload)
    }
}

