#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let authors = if meta.is_blind { () } else { meta.authors }
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(membership).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let value(k) = meta.at(k, default: "")
  let filled(v)=v not in (none,"",[],[ ],())
  let journal = value("journal_name")
  let med=lower(journal) in ("medicina","medicina-lithuania","medicina (lithuania)","medicina (kaunas)")
  let nursing=lower(journal)=="nursing reports"
  let targeted=lower(journal) in ("cells","metabolites","proteomes","journal of molecular pathology","jmp","oceans","poultry","epidemiologia","women","appliedmath","applied math","hydrology","sustainable chemistry","agriengineering","hydrogen","microplastics","solar","soil systems","polysaccharides","c","c — journal of carbon research","c—journal of carbon research","c-journal of carbon research","journal of sensor and actuator networks","oxygen","pollutants","geomatics","network","infrastructures","thermo","separations","lubricants","compounds","hygiene","vision","vision (switzerland)","data","automation","signals","diversity","diversity (basel)","diversity-basel","vehicles","civileng","geotechnics","environments","galaxies","ruminants","construction materials","inventions","modelling","mining","informatics","iot","chemosensors","reactions","particles","fuels","plasma","actuators","applied biosciences","biotech","epigenomes","earth","land","resources","resources (basel)","resources-basel","symmetry","symmetry (basel)","symmetry-basel","multimodal technologies and interaction","applied system innovation","computers","future internet","membranes","fermentation","fermentation (basel)","fermentation-basel","journal of marine science and engineering","fintech","seeds","universe","information","information (switzerland)","climate","chemengineering","micromachines","ecologies","geographies")
  let plain-abstract=lower(journal) in ("cells","proteomes","oceans","poultry","women","appliedmath","applied math","hydrology","sustainable chemistry","agriengineering","hydrogen","microplastics","solar","soil systems","polysaccharides","c","c — journal of carbon research","c—journal of carbon research","c-journal of carbon research","journal of sensor and actuator networks","oxygen","pollutants","geomatics","network","infrastructures","thermo","separations","lubricants","compounds","hygiene","vision","vision (switzerland)","data","automation","signals","diversity","diversity (basel)","diversity-basel","vehicles","civileng","geotechnics","environments","galaxies","ruminants","construction materials","inventions","modelling","mining","informatics","iot","chemosensors","reactions","particles","fuels","plasma","actuators","applied biosciences","biotech","earth","land","resources","resources (basel)","resources-basel","symmetry","symmetry (basel)","symmetry-basel","multimodal technologies and interaction","applied system innovation","computers","future internet","membranes","fermentation","fermentation (basel)","fermentation-basel","journal of marine science and engineering","fintech","seeds","universe","information","information (switzerland)","climate","chemengineering","micromachines","ecologies","geographies")
  let safe-slot(k)=slots.at(if meta.is_blind{k+"-blind"}else{k},default:none)
  let abs-parts=if med {
    (("abstract-background-objectives",[Background and Objectives:]),("abstract-methods",[Materials and Methods:]),
      ("abstract-results",[Results:]),("abstract-conclusions",[Conclusion:]))
  } else {
    (("abstract-background-objectives",[Background/Objectives:]),("abstract-methods",[Methods:]),
      ("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]))
  }
  let registration=value(if meta.is_blind{"registration_blind"}else{"registration"})
  let public-involvement=value(if meta.is_blind{"public_involvement_blind"}else{"public_involvement"})
  let report-guide=value(if meta.is_blind{"reporting_guideline_blind"}else{"reporting_guideline"})
  let structured=abs-parts.filter(p=>filled(slots.at(p.first(),default:none)))
  let writing=filled(slots.at("body",default:none)) or filled(slots.at("abstract",default:none)) or structured.len()>0
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))

  let simple-required=lower(journal) in ("animals","insects","biology","current oncology","tomography","ruminants")
  let date = value("version_date")
  let version = if journal != "" and date != "" { [Version #date submitted to #journal] }
    else if journal != "" { [Submitted to #journal] } else { [] }
  let m = (left: 35.5pt, right: 35.5pt, top: 73pt, bottom: 53pt)
  let inset = 130.5pt
  let lead = 8.8pt
  let shown = if value("article_type") == "" { "Article" } else { value("article_type") }
  let nursing-research=nursing and lower(shown) not in ("editorial","letter","letter to the editor","commentary","correction","retraction")
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: names)
  set text(lang: meta.lang_code, font: latin-serif, size: 10pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead)
  set page(paper: "a4", margin: m,
    header: context {
      if counter(page).get().first() > 1 {
        let idx = counter(page).display("1")
        let total = counter(page).final().first()
        set text(size: 8pt)
        set par(first-line-indent: 0pt)
        grid(columns: (1fr, auto), version, [#idx of #total])
        v(2pt)
        line(length: 100%, stroke: 0.4pt)
      }
    },
    footer: context {
      if counter(page).get().first() == 1 and version != [] {
        set text(size: 8pt)
        set par(first-line-indent: 0pt)
        line(length: 100%, stroke: 0.4pt)
        version
      }
    })
  {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    v(22pt)
    text(size: 10pt, style: "italic", shown)
    v(3pt)
    text(font: latin-serif, size: 18pt, weight: "bold", meta.title)
    if authors.len() > 0 {
      v(7pt)
      text(size: 10pt, weight: "bold", authors.map(a => {
        let markers = if membership(a).len()==0{[]}else{membership(a).map(u=>str(units.position(x=>x==u)+1)).join(",")}
        let suffix = if a.at("corresponding", default: false) { if markers == [] { text("*") } else { text(",*") } } else { [] }
        [#a.name#super([#markers#suffix#if a in equal{[†]}])]
      }).join([, ]))
    }
  }

  set par.line(numbering: if meta.at("line_numbers",default:true){n => text(size: 5pt, str(n))}else{none}, number-align: right,
    number-margin: right, number-clearance: 13pt, numbering-scope: "document")
  pad(left: inset, {
    show heading: set text(font: latin-serif, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    show heading.where(level: 1): set text(size: 12pt)
    show heading.where(level: 2): set text(size: 10pt, style: "italic", weight: "regular")
    show heading.where(level: 3): set text(size: 10pt, style: "italic", weight: "regular")
    show heading.where(level: 4): set text(size: 10pt, weight: "regular")
    show heading: set block(above: 10pt, below: 5pt)
    show table: set par.line(numbering: none)
    show figure: set par.line(numbering: none)
    show footnote.entry: set par.line(numbering: none)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.caption: set text(size: 9pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt)
    show table: set text(size: 9pt)
    show footnote.entry: set text(size: 8pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    let address-authors=authors.filter(a=>filled(a.at("present_address",default:"")) and a.present_address not in membership(a))
    if units.len() > 0 or contacts.len() > 0 or equal.len()>0 or address-authors.len()>0 {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
      set par.line(numbering: none)
      v(12pt)
      for (i, unit) in units.enumerate() {
        let email-list = authors.filter(a => unit in membership(a) and a.at("email", default: "") != "").map(a => a.email).dedup()
        grid(columns: (14pt, 1fr), super(str(i + 1)), [#unit#if email-list.len() > 0 [; #email-list.join("; ")]])
      }
      for a in contacts {
        grid(columns: (14pt, 1fr), text("*"), [Correspondence: #a.email])
      }
      for a in address-authors {
        grid(columns: (14pt, 1fr), [], [Present address (#a.name): #a.present_address])
      }
      if equal.len()>0 {grid(columns:(14pt,1fr),text("†"),[These authors contributed equally to this work.])}
    }
    let simple=slots.at("simple-summary",default:none)
    if filled(simple) or (simple-required and writing){
      block(above:11pt,below:6pt,text(weight:"bold")[Simple Summary])
      if filled(simple){block({set par(first-line-indent:0pt);simple})}
    }
    let highlights=slots.at("highlights",default:none)
    let findings=slots.at("highlights-findings",default:none)
    let implications=slots.at("highlights-implications",default:none)
    let highlights-required=lower(journal) in ("smart cities","systems","forecasting","advances in respiratory medicine","arm") and lower(shown) in ("article","research article")
    if filled(highlights) or (highlights-required and writing) or filled(findings) or filled(implications){
      block(above:11pt,below:6pt,text(weight:"bold")[Highlights])
      if filled(highlights){block({set par(first-line-indent:0pt);highlights})}
      if filled(findings){block({set par(first-line-indent:0pt);strong([What are the main findings?]);findings})}
      if filled(implications){block({set par(first-line-indent:0pt);strong([What are the implications of the main findings?]);implications})}
    }
    if "abstract" in slots or structured.len()>0 or filled(registration) or (nursing-research and writing) {
      v(11pt)
      block(above: 3pt, below: 6pt, text(weight: "bold")[Abstract])
      set par(first-line-indent: 0pt)
      if "abstract" in slots {slots.abstract; if filled(slots.abstract) and structured.len()>0 {if plain-abstract{[ ]}else{parbreak()}}}
      let parts=if targeted and not plain-abstract and filled(registration) and structured.len()>0{abs-parts.filter(p=>filled(slots.at(p.first(),default:none)) or p.first()=="abstract-methods")}else{structured}
      for (i,p) in parts.enumerate() {
        if i>0 {[ ]}
        if plain-abstract{slots.at(p.first())}
        else{[#strong(p.last()) #slots.at(p.first(),default:[])]}
        if targeted and not plain-abstract and p.first()=="abstract-methods" and filled(registration){[ #registration]}
      }
      if targeted and filled(registration) and (plain-abstract or structured.len()==0){[ #registration]}
    }
    if not targeted and (filled(registration) or (nursing-research and writing)){
      block[
        #set par(first-line-indent:0pt)
        #if filled(registration){registration}else{strong([Registration status:])}
      ]
    }
    if meta.keywords_list.len() > 0 {
      block[
        #set par(first-line-indent: 0pt)
        *Keywords:* #meta.keywords_list.join("; ")
      ]
    }
    let contribution=slots.at("key-contribution",default:none)
    if filled(contribution) or (lower(journal)=="toxins" and writing) {
      block[
        #set par(first-line-indent: 0pt)
        *Key Contribution:* #contribution
      ]
    }
    line(length: 100%, stroke: 0.35pt)
    set heading(numbering: "1.1.")
    if filled(safe-slot("ai-research")){
      let body=slots.body
      let nodes=if filled(body){body.at("children",default:(body,))}else{()}
      let start=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("method","methods","materials and methods","material and methods","methodology"))
      let disclosure()={heading(level:2,numbering:none)[Use of generative AI in research];safe-slot("ai-research")}
      if start!=none{
        let next=nodes.slice(start+1).position(e=>e.func()==heading and e.depth==1)
        let stop=if next==none{nodes.len()}else{start+1+next}
        nodes.slice(0,stop).join();disclosure();nodes.slice(stop).join()
      }else{nodes.join();heading(numbering:none)[Materials and Methods];disclosure()}
    }else{slots.body}
    if filled(slots.at("supplementary-materials",default:none)){
      block(width:100%,sticky:true,strong([Supplementary Materials:]))
      slots.at("supplementary-materials")
    }
    let statement(label, val, required:false) = if filled(val) or (required and writing) {
      block[
        #set par(first-line-indent: 0pt)
        #strong(label) #val
      ]
    }
    if not meta.is_blind {
      statement([Author Contributions:], value("contributions"),required:true)
      statement([Funding:], value("funding"),required:true)
      statement([Institutional Review Board Statement:], value("ethics"),required:true)
      statement([Informed Consent Statement:], value("consent"),required:true)
    }
    if meta.is_blind{
      statement([Author Contributions:],value("contributions_blind"))
      statement([Funding:],value("funding_blind"))
      statement([Institutional Review Board Statement:],value("ethics_blind"))
      statement([Informed Consent Statement:],value("consent_blind"))
    }
    statement([Data Availability Statement:], value(if meta.is_blind { "anonymous_data" } else { "data" }),required:not targeted or not meta.is_blind)
    if (not meta.is_blind and "acknowledgements" in slots) or filled(safe-slot("ai-writing")){
      heading(numbering: none)[Acknowledgments]
      if not meta.is_blind and "acknowledgements" in slots{slots.acknowledgements}
      if filled(safe-slot("ai-writing")){parbreak();safe-slot("ai-writing")}
    }
    statement([Conflicts of Interest:], value(if meta.is_blind { "anonymous_conflicts" } else { "conflicts" }),required:not targeted or not meta.is_blind)
    statement([Reporting Guideline:], report-guide,required:nursing-research)
    statement([Patient and Public Involvement:], public-involvement,required:nursing-research)
    if "appendix" in slots {
      heading(numbering: none)[Appendix]
      counter(heading).update(0)
      set heading(numbering: "A.1.")
      slots.appendix
    }
    if slots.bibliography != none and slots.bibliography != [] {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 9pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 13pt)
    }
  })
}
