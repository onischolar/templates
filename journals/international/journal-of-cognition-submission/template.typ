#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let key(k)=if named{k}else{k+"-blind"}
  let lead=6pt
  let typ=meta.at("article_type",default:"research")
  let stage1=typ=="rr1"
  let stage2=typ=="rr2"
  let uses-data=typ in ("research","brief","rr2","data","materials") or meta.at("uses_data",default:false) or (stage1 and present("pilot-data"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,align(center,h.body))
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  show table:set text(size:10pt)
  set table(stroke:(x:none,y:.5pt),inset:4pt,align:left+top)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(left)
  set figure(gap:6pt)
  show figure.where(kind:"algorithm"):set par(leading:lead,spacing:6pt)
  show figure.where(kind:"algorithm"):set block(above:8pt,below:8pt)
  show figure.where(kind:"theorem").or(figure.where(kind:"proof")):set block(above:6pt,below:6pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  let table-content(body)=context{
    let start=here()
    let tc=counter("joc-table-note")
    tc.update(0)
    {
      show footnote:f=>{tc.step();context{let n=numbering("a",tc.get().first());[#super(n)#metadata((location:f.location(),mark:n,body:f.body))<joc-table-note>]}}
      body
    }
    context for m in query(selector(<joc-table-note>).after(start).before(here())){
      block(width:100%,text(font:latin-sans,size:9pt,[*Note.* #m.value.mark. #m.value.body]))
    }
  }
  show:oni-figures.with(layout:p=>{
    let cap=if p.number!=none{block(width:100%,sticky:p.above,{
      if p.kind==table{block(p.number);block(emph(p.title))}else{[#p.number: #p.title]}
    })}else{p.captions}
    p.words
    if p.above{cap;v(6pt,weak:true)}
    if p.kind==table{table-content(p.body)}else{p.body}
    if not p.above{v(6pt,weak:true);cap}
    if p.translated!=none{block(p.translated)}
    if p.note!=none{block(text(font:latin-sans,size:9pt,[*Note.* #p.note]))}
    p.footnotes
  })
  let nc=counter("joc-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<joc-endnote>#link(label("joc-note-"+str(n)),super(str(n)))]
    }
  }
  let endnotes()=context{
    let entries=query(<joc-endnote>).map(m=>m.value)
    if entries.len()>0 or present("endnotes") or present("notes"){
      heading[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("joc-note-"+str(e.n))#e.n. #e.body])}
      s("endnotes");s("notes")
    }
  }
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let title-info()={
    if has(meta.title){block(width:100%,below:12pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if authors.len()>0{
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        for v in units(a)+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has){block(v)}
        if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author])}
      }
      section("Author note","author-note");section("Contact details","contact-details");section("Prior presentation","source-note")
      v(8pt)
    }else{section("Prior presentation","source-note-blind")}
  }
  let abstract()={
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){heading[Abstract];parts.filter(present).map(s).join([ ]);parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if present("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
  }
  let decls()={
    if uses-data or present(key("data-availability")){heading[Data Accessibility Statement];s(key("data-availability"))}
    heading[Ethics and consent]
    if present(key("ethics")){s(key("ethics"))}else if meta.at("ethics_not_required",default:false){block([Ethical approval was not required.])}
    if present(key("consent")){s(key("consent"))}else if meta.at("consent_not_required",default:false){block([Participant consent was not required.])}
    section("Consent for publication",key("consent-publication"))
    if named{section("Acknowledgements","acknowledgements")}
    section("Funding information",key("funding"))
    heading[Competing interests]
    if present(key("conflicts")){s(key("conflicts"))}else if meta.at("no_competing_interests",default:false){[The authors have no competing interests to declare.]}
    section("Authors’ contributions",key("author-contributions"))
    section("Code availability",key("code-availability"))
    section("Materials availability",key("materials-availability"))
    section("Human and animal research compliance",key("human-animal-compliance"))
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:5pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)) in ("methods","materials and methods","method","methodology"))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth==1)}
    let methods()={section("AI use declaration",key("ai-declaration"));section("Permissions for materials and methods",key("permissions"));if stage1{section("Proposed analyses","analysis-plan");section("Timeline","rr-timeline")}}
    oni-run-in-headings({for (i,x) in items.enumerate(){if stop!=none and i==stop{methods()};x};if stop==none{methods()}},levels:(4,5))
    if stage1{section("Pilot Data","pilot-data")}
    let url=meta.at(if named{"preregistered_protocol_url"}else{"preregistered_protocol_url_blind"},default:"")
    if stage2 or has(url){heading(level:2)[Preregistered protocol];if has(url){link(url)}}
    if stage2{section("Exploratory analyses","exploratory-analyses")}
    if not stage1 and present("analysis-plan"){section("Analysis plan","analysis-plan")}
    if not stage1 and present("rr-timeline"){section("Timeline","rr-timeline")}
    if not stage1 and present("pilot-data"){section("Pilot Data","pilot-data")}
    if not stage2 and present("exploratory-analyses"){section("Exploratory analyses","exploratory-analyses")}
    s("tables");s("figures")
  }
  let capture(input,source-only:false)={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<joc-image>])
        if not source-only{
          if n!=none{block([#strong[#f.supplement #n:] #if title!=none{title}])}
          if p!=none{if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes}
          block([Figure file accompanies the submission separately.])
        }
      }else if not source-only{f}
    }
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect).or(table):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(input)
    }else{input}
  }
  let images()=context for (i,r) in query(<joc-image>).map(m=>m.value).enumerate(){
    if i>0{pagebreak(weak:true)}
    if r.n!=none{block([#strong[#r.supplement #r.n:] #if r.title!=none{r.title}])}
    r.body
    if r.translated!=none{block(r.translated)}
    if r.note!=none{block(r.note)}
    {show footnote:f=>f.body;r.footnotes}
  }
  let appendix()=if present("appendix"){set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0);show heading.where(level:1):h=>block(width:100%,align(center,[Appendix #counter(heading).display(h.numbering). #h.body]));s("appendix")}
  let supplement()={heading[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption")}
  let cover-fields=("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material","rr-scientific-case","rr-support-approvals","rr-data-sharing","rr-protocol-registration","rr-post-ipa-data","rr-lab-log")
  let cover()=if named{
    section("Cover letter","cover-letter")
    for (t,k,required) in (("Scientific case and replication value","rr-scientific-case",stage1),("Necessary support and approvals","rr-support-approvals",stage1),("Anticipated timeline","rr-timeline",stage1),("Raw data, materials and laboratory log sharing","rr-data-sharing",stage1),("Protocol registration commitment","rr-protocol-registration",stage1),("Certification that non-pilot data were collected after in-principle acceptance","rr-post-ipa-data",stage2),("Public laboratory log","rr-lab-log",stage2)){
      if required or present(k){heading(level:2,t);s(k)}
    }
    section("Suggested reviewers","reviewer-suggestions");section("Excluded reviewers","reviewer-exclusions");section("Re-use of material","reuse-material")
  }
  if mode=="title"{title-info();abstract();return}
  if mode=="cover"{title-info();cover();return}
  if mode=="supplement"{title-info();supplement();refs();return}
  if mode=="figures"{capture({body();appendix()},source-only:true);images();return}
  title-info();abstract()
  if mode=="complete"{body();appendix()}else{capture({body();appendix()})}
  decls();endnotes();refs()
  section("Figure legends","figure-legends");section("Table legends","table-legends")
  if mode=="complete"{if present("supplement") or present("supplementary-caption"){supplement()};if named{cover()}}
  else{if present("supplement") or present("supplementary-caption"){section("Supplementary material captions","supplementary-caption");block([Supplementary information accompanies the manuscript separately.])};if named and (cover-fields.any(present) or (stage1 and present("rr-timeline"))){block([The cover letter accompanies the submission separately.])}}
}
