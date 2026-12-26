#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ],())
  let mode=get("grant_type",d:"bsg")
  let consortium=mode=="rcg"
  let authors=if meta.is_blind{()}else{meta.authors}
  let grant-name=if consortium{[Research Consortium Grant (RCG)]}else if mode=="ysg"{[Young Scholars Grant (YSG)]}else{[Basic Science Grant (BSG)]}
  let lead=if meta.is_blind{[]}else if filled(get("pi_name")){get("pi_name")}else if authors.len()>0{authors.first().name}else{[]}
  let addr(a)={
    let units=a.at("affiliation_list",default:())
    if units!=none and units.len()>0{units.map(u=>u.at("name",default:"")).filter(filled).join("; ")}
    else{a.at("affiliation",default:"")}
  }
  let pi-inst=if meta.is_blind{[]}else if filled(get("institution")){get("institution")}else if authors.len()>0{addr(authors.first())}else{[]}
  let footer-title=if filled(get("short_title")){get("short_title")}else{meta.title}
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(end,[Continued]);v(4pt)})},repeat-caption:true)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
  set par(leading:7.25pt,spacing:7.25pt,justify:false,first-line-indent:0pt)
  set page(paper:"us-letter",margin:1in,numbering:"1",header:none,
    footer-descent:16pt,footer:context{
      set text(size:9pt)
      set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
      line(length:100%,stroke:.4pt)
      grid(columns:(1fr,auto),align:(left+top,right+bottom),column-gutter:8pt,
        [#footer-title],counter(page).display("1"))
    })
  set heading(numbering:none)
  show heading:set text(size:10pt,top-edge:10pt,bottom-edge:0pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  show heading:set block(above:15.25pt,below:7.25pt,sticky:true)
  set figure(gap:7pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(inset:(x:4pt,top:3pt,bottom:6pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let prose(c)={
    set par(first-line-indent:15pt)
    c
  }
  let put(k)=if filled(s(k)){prose(s(k))}
  let section(n,t)=heading(level:1,[Section #n: #t])
  strong([Project Proposal Template:]);parbreak()
  [#grant-name];parbreak()
  [#if consortium{[Primary Principal Investigator (PPI) Name:]}else{[Principal Investigator (PI) Name:]} #lead];parbreak()
  [#if consortium{[PPI Institution & Country:]}else{[PI Institution:]} #pi-inst]
  if consortium and not meta.is_blind{
    if filled(get("secondary_pis")){
      for (i,row) in str(get("secondary_pis")).split("\n").enumerate(){
        if filled(row){parbreak();[Secondary Principal Investigator (SPI#(i+1)): #row]}
      }
    }else{
      for (i,a) in authors.slice(calc.min(1,authors.len())).enumerate(){
        parbreak();[Secondary Principal Investigator (SPI#(i+1)) Name: #a.name]
        if filled(addr(a)){parbreak();[SPI#(i+1) Institution & Country: #addr(a)]}
      }
    }
  }
  section(1,[Proposal Title])
  meta.title
  section(2,[Abstract])
  put("abstract")
  section(3,[Proposal Keywords])
  if filled(meta.keywords){meta.keywords}
  section(4,[Research Team Summary])
  if authors.len()>0{
    for a in authors{[ #a.name#if filled(addr(a)){[ — #addr(a)]} ];parbreak()}
  }
  put("team")
  section(5,[Budget and Timeline])
  [Project Budget: #if filled(get("budget")){[#get("budget") SAR]}];parbreak()
  [Project Duration: #if filled(get("duration")){[#get("duration") Months]}]
  section(6,[RDIA’s Focus Areas])
  let focus=get("focus")
  if focus=="health"{[Health & Wellness]}
  else if focus=="sustainability"{[Sustainability and Essential Needs]}
  else if focus=="energy"{[Energy and Industrials]}
  else if focus=="economy"{[Economies of the Future]}
  put("focus")
  section(7,[Background and Motivation])
  put("body")
  put("background")
  section(8,[Literature Review])
  put("literature-review")
  section(9,[Aims and Objectives])
  put("aims")
  section(10,[Research Plan and Methodology])
  put("methodology")
  section(11,if consortium{[Consortium establishment Management Plan and Timeline]}else{[Management Plan and Timeline]})
  put("management")
  section(12,[Use of Funds/Resource Allocation])
  put("resources")
  section(13,[Success & Impact])
  put("impact")
  section(14,[Gantt Chart])
  put("gantt-chart")
  section(15,[References])
  if filled(s("bibliography")) or filled(s("bib_manual")){render-bib(s("bibliography"),size:10pt,leading:7.25pt,entry-spacing:7.25pt)}
}
