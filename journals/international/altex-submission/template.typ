#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let short=g("article_type")=="short"
  let fs=if short{9pt}else{12pt}
  let lead=if short{1.35pt}else{8.7pt}
  let line-on=g("line_numbers",d:true) and mode in ("manuscript","complete")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:fs,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if line-on
  set heading(numbering:none)
  show heading:set text(size:fs,weight:"bold")
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:fs - 1pt,weight:"bold")
  show heading.where(level:5):set text(size:fs - 1pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",supplement:[Eq.])
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:fs - 1pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,text(size:fs + 5pt,weight:"bold",meta.title))}
  let section(k,t)=if has(s(k)){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(units).flatten().dedup()
  let note-body(body,note:none)=context{
    let saved=counter(footnote).get()
    let start=here()
    let tc=counter("altex-table-note")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<altex-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,note)}
    context{for m in query(selector(<altex-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
    counter(footnote).update(saved)
  }
  show footnote.entry:f=>context if not query(<altex-table-note>).any(m=>m.value.loc==f.note.location()){f}
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    p.captions
    note-body(p.body,note:p.note)
    p.footnotes
  }else{oni-figure-layout(p)})
  let ident()=if named{
    if authors.len()>0{block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(aff.position(x=>x==u)+1)).join(","))}]).join(", "))}
    for (i,u) in aff.enumerate(){block([#super(str(i+1)) #u])}
    let ca=authors.find(a=>a.at("corresponding",default:false))
    if ca==none and authors.len()>0{ca=authors.first()}
    if ca!=none{
      block([*Correspondence:* #g("academic_title") #ca.name#if has(g("correspondence_address")){[, #g("correspondence_address")]}else if has(ca.at("address",default:"")){[, #ca.address]}#if has(ca.at("email",default:"")){[, #link("mailto:"+ca.email,ca.email)]}])
    }
    for a in authors{
      if has(a.at("orcid",default:"")){block([#a.name — ORCID: #a.orcid])}
      if has(a.at("present_address",default:"")){block([Present address — #a.name: #a.present_address])}
    }
  }
  let front()={
    block(text(weight:"bold",g("article_type",d:"research").replace("research","Research Article").replace("review","Review Article").replace("concept","Concept Article").replace("opinion","Opinion Article").replace("short","Short Communication").replace("consensus","Consensus Report").replace("benchmark","BenchMarks")))
    title();ident()
    heading(numbering:none)[Summary];s("abstract")
    heading(numbering:none)[Plain language summary];s("lay-summary")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let lower-title(h)=if h==none{""}else{lower(h.body.at("text",default:""))}
  let manuscript()={
    counter(heading).update(0)
    set heading(numbering:"1.1")
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let groups=()
    let gr=(head:none,items:())
    for e in nodes{
      if e.func()==heading and e.depth==1{
        if gr.head!=none or gr.items.len()>0{groups.push(gr)}
        gr=(head:e,items:())
      }else{gr.items.push(e)}
    }
    if gr.head!=none or gr.items.len()>0{groups.push(gr)}
    let methods=false
    let intro=false
    let extra()={
      if has(safe("ethics")){heading(level:2)[Ethics];safe("ethics")}
      if has(safe("consent")){heading(level:2)[Consent];safe("consent")}
      if has(safe("research-ai")){heading(level:2)[Use of generative AI in research];safe("research-ai")}
    }
    for item in groups{
      let t=lower-title(item.head)
      if not methods and t in ("results","discussion","results and discussion") and ("ethics","consent","research-ai").any(k=>has(safe(k))){heading[Materials and Methods];extra();methods=true}
      if item.head!=none{
        if not intro and t=="introduction"{
          if has(s("abbreviations")){heading([#item.head.body#footnote([Abbreviations: #s("abbreviations")])])}else{item.head}
          intro=true
        }else{item.head}
      }
      item.items.join()
      if not methods and t in ("methods","materials and methods","material and methods","methodology"){extra();methods=true}
      parbreak()
    }
    if not intro and has(s("abbreviations")){block([Abbreviations: #s("abbreviations")])}
    if not methods and ("ethics","consent","research-ai").any(k=>has(safe(k))){heading[Materials and Methods];extra()}
    s("tables");s("figures")
    section("figure-legends",[Additional figure legends])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:4pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let statements()={
    if has(safe("disclaimer")){heading(numbering:none)[Disclaimer];safe("disclaimer")}
    heading(numbering:none)[Use of generative artificial intelligence]
    if has(safe("ai-declaration")){safe("ai-declaration")}
    else if has(safe("research-ai")){safe("research-ai")}
    else if g("no_ai",d:false){[No generative AI tools were used.]}
    heading(numbering:none)[Conflict of interest]
    if has(safe("conflicts")){safe("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    heading(numbering:none)[Data availability]
    if has(safe("data-availability")){safe("data-availability")}else if g("no_data",d:false){[No datasets were generated or analyzed during this study.]}
    heading(numbering:none)[Funding]
    if has(safe("funding")){safe("funding")}else if g("no_funding",d:false){[No funding was received.]}
    if named{section("acknowledgements",[Acknowledgements])}
    heading(numbering:none)[Author contributions]
    safe("author-contributions")
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplement",[Supplementary material])
    if has(s("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:(..ns)=>[Appendix #numbering("A",ns.pos().first())])
      let nodes=s("appendix").at("children",default:(s("appendix"),))
      if not nodes.any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix A]}
      s("appendix")
    }
  }
  if mode=="cover"{title();ident();if named{s("cover-letter")};return}
  if mode=="response"{title();if named{s("reviewer-response")};return}
  if mode=="supplement"{title();supplement();refs();return}
  front()
  manuscript()
  refs()
  statements()
  let has-si=has(s("supplement")) or has(s("appendix"))
  if mode=="complete"{
    if has-si{pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    if named and has(s("reviewer-response")){pagebreak(weak:true);section("reviewer-response",[Response to reviewers])}
  }else{
    if has-si{notice([Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){notice([The response to reviewers is supplied separately.])}
  }
}
