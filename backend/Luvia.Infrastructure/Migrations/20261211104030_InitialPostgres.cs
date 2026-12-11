using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Luvia.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class InitialPostgres : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "WardrobeItems",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    UserId = table.Column<string>(type: "character varying(128)", maxLength: 128, nullable: false),
                    OriginalImageUrl = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                    ProcessedImageUrl = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                    Kind = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    Category = table.Column<string>(type: "character varying(30)", maxLength: 30, nullable: false),
                    Color = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    Style = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Formality = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Season = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Pattern = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Material = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    Fit = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    JewelryType = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    JewelryMaterial = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    NeedsReview = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    IsAvailable = table.Column<bool>(type: "boolean", nullable: false),
                    IsLayered = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_WardrobeItems", x => x.Id);
                });

            migrationBuilder.CreateIndex(
                name: "IX_WardrobeItems_UserId",
                table: "WardrobeItems",
                column: "UserId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "WardrobeItems");
        }
    }
}
