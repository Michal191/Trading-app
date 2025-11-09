from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api import bots, trades, positions, approvals, notifications
from app.db.database import engine, Base

# Create database tables
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="Trading Bot API",
    description="API for Trading Bot Mobile Application",
    version="1.0.0"
)

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify exact origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(bots.router, prefix="/api/bots", tags=["bots"])
app.include_router(trades.router, prefix="/api", tags=["trades"])
app.include_router(positions.router, prefix="/api", tags=["positions"])
app.include_router(approvals.router, prefix="/api/approvals", tags=["approvals"])
app.include_router(notifications.router, prefix="/api/notifications", tags=["notifications"])


@app.get("/")
async def root():
    return {
        "message": "Trading Bot API",
        "version": "1.0.0",
        "status": "running"
    }


@app.get("/health")
async def health_check():
    return {"status": "healthy"}


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
