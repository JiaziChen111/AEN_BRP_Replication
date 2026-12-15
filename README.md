# Readme file for the AEN_BRP_Replication materials

## 1. Basic information

| Item | Content |
| --- | --- |
| Paper title | Treasury Bond Excess Return Predictability: The Role of an Aligned Economic Narratives Index |
| Authors | Jiazi Chen, Zhiwu Hong |
| Journal | International Review of Financial Analysis |
| Recommended citation | Please cite Chen and Hong (2026, International Review of Financial Analysis, DOI: 10.1016/j.irfa.2026.105576) when using the AEN index or these codes. |

## 2. Environment

| Item | Content |
| --- | --- |
| MATLAB version | R2023a |
| Operating system | Windows 11 |
| File location | `D:\AEN_BRP_Replication\Code\...`<br><br>After downloading the repository, place the entire folder at `D:\AEN_BRP_Replication\`. The main scripts are located under `D:\AEN_BRP_Replication\Code\Main_Analysis`. If you save the code to a different directory, you will need to adjust the file paths inside the MATLAB scripts accordingly. |

## 3. Run order

**Step 1:** following the URLs in the paper, download all external data into `Code/Main_Analysis/data/` and `Code/Appendix/data/` (Fama-Bliss data require a CRSP subscription).

**Step 2:** run `yield_data_process_lw.m` / `_gsw.m` / `_fb.m` and `construct_CPo.m` to build the `US_regrVar_*.mat` and CPo factor .mat input files.

**Step 3:** run `Out_of_Sample_Forecast_h12_LW.m` (the core engine, recursing over 347 forecast origins), `Out_of_Sample_Forecast_h1_h3_h6_LW.m`, and `Out_of_Sample_Forecast_h12_GSW_FB.m` to generate the `Rec_*.mat` files under `forecast_results/`.

**Step 4:** run `Table_1.m` through `Table_11.m`, `Table_B1.m` through `Table_B11.m`, and `Figure_1.m` / `Figure_2.m` / `Figures_3_and_4.m` in order. Results are written to the matching sheets of `Main_Results.xlsx` and `Appendix_Results.xlsx`; figures are saved as `Figure_*.pdf`.

*Note: both Results.xlsx workbooks ship with the package, so users can verify every number cell by cell without re-running the code.*

## 4. Script-output mapping: Main_Analysis (replication guide)

| Script | Output (paper table/figure -> saved location) | Note |
| --- | --- | --- |
| `yield_data_process_lw.m` | Builds `US_regrVar_1961M6_2019M10_LW.mat` (main-analysis regression input) | |
| `yield_data_process_gsw.m` | Builds `US_regrVar_*_GSW.mat` (Table 9 input) | |
| `yield_data_process_fb.m` | Builds `US_regrVar_*_FB.mat` (Table 9 input; requires CRSP data) | |
| `construct_CPo.m` | Builds the CPo factor (`CPo_cf` / `CPo_updated_trend.mat`) | |
| `Out_of_Sample_Forecast_h12_LW.m` | `forecast_results/Rec_*.mat`: h=12 recursive forecasts (input for Tables 4, 5, 8, 11, Figures 2, 3, 4 and the appendix tables) | |
| `Out_of_Sample_Forecast_h1_h3_h6_LW.m` | h=1/3/6 forecast records (Table 10 input) | |
| `Out_of_Sample_Forecast_h12_GSW_FB.m` | h=12 forecast records for the GSW and FB curves (Table 9 input) | |
| `Table_1.m` | Table 1 (summary statistics) -> `Main_Results.xlsx/Table_1` | |
| `Table_2.m` | Table 2 (in-sample regressions) -> sheet `Table_2` | |
| `Table_2_Spanning_Test.m` | Spanning tests accompanying Table 2 -> sheet `Table_2` | run `Table_2.m` first, then run `Table_2_Spanning_Test.m` |
| `Table_3.m` | Table 3 (competitor controls) -> sheet `Table_3` | |
| `Table_4.m` | Table 4 (R2_OOS) -> sheet `Table_4` | |
| `Table_5.m` | Table 5 (CER gains) -> sheet `Table_5` | |
| `Table_6.m` | Table 6 (each topic) -> sheet `Table_6` | |
| `Table_7.m` | Table 7 (macroeconomic) -> sheet `Table_7` | |
| `Table_8.m` | Table 8 -> sheet `Table_8` | |
| `Table_9.m` | Table 9 (GSW and Fama-Bliss alternative yield curves) -> sheet `Table_9` | |
| `Table_10.m` | Table 10 (h=1/3/6 holding periods) -> sheet `Table_10` | |
| `Table_11.m` | Table 11 (PLS vs PCA vs EW) -> sheet `Table_11` | |
| `Figure_1.m` | Figure 1 (AEN index and excess returns) -> `Figure_1.pdf` | |
| `Figure_2.m` | Figure 2 (DCSPE) -> `Figure_2.pdf` | |
| `Figures_3_and_4.m` | Figure 3 (DCRU), Figure 4 (DCPR) -> `Figure_3.pdf`, `Figure_4.pdf` | |

## 5. Script-output mapping: Appendix

| Script | Output (paper table -> saved location) | Note |
| --- | --- | --- |
| `Table_B1.m` | Table B.1 (maxMSFE-F reality check) -> `Appendix_Results.xlsx/Table_B1` | This script uses pre-computed forecast results. Please copy the required forecast files from `Main_Analysis/forecast_results` to `Appendix/forecast_results` in advance to skip re-running the forecasting step. Individual model runtimes are commented within the code, and the overall computation is time-consuming. |
| `Table_B2_B3.m` | Table B.2 (20bp cost CER); Table B.3 (turnover and Sharpe ratio) | |
| `Table_B4.m` | Table B.4 (sign-constrained forecasts) | |
| `Table_B5.m` | Table B.5 (excluding Tech narratives) | |
| `Table_B6.m` | Table B.6 (annual non-overlapping samples) | |
| `Table_B7.m` | Table B.7 (across-maturity average AEN) | |
| `Table_B8.m` | Table B.8 (AR/ARMA benchmarks) | |
| `Table_B9.m` | Table B.9 (risk aversion gamma=2-10) | |
| `Table_B10.m` | Table B.10 (Shiller narrative AEN) | |
| `Table_B11.m` | Table B.11 (t-1 lagged AEN) | |

## 6. Reproducibility notes

- Forecast origins: 347 recursive origins (1989M12-2018M10); at each origin the two-stage PLS and the predictive regression are re-estimated. See Appendix A of the paper for pseudo-code.

## 7. License and data terms

Code is released under the MIT License，derived data are released under CC BY 4.0 (LICENSE-data.txt).

Third-party data are provided by their original authors' websites and retain their original terms of use. Some utility functions in `functions/` were collected from public sources and credit their original authors in the header comments.

**Fama–Bliss (1987) data (CRSP subscription).** The Fama–Bliss discount-bond prices/yields are CRSP subscription data and are **not included** in this package:

- `Code/Main_Analysis/data/FB_monthly.xlsx` is a placeholder template that contains only the date column and the 1Y–5Y maturity headers; the yield entries are left blank.
- `Code/Main_Analysis/data/US_regrVar_1961M6_2019M10_FB.mat` stores only the derived 12-month excess returns (2Y–5Y) computed from the original FB data; the underlying prices/yields cannot be recovered from this file.
- To reproduce the FB-curve columns from scratch, obtain the Fama–Bliss data through a CRSP subscription, fill the yields into `FB_monthly.xlsx`, and then run `yield_data_process_fb.m`. Without CRSP access, the FB columns in Table 9 can only be verified against the pre-computed `.mat` file shipped with this package.
