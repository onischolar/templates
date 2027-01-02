#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=get("document_part",d:"main")
  let field(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:15.6pt,spacing:8pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:4pt,align:left+top)
  show table:set par.line(numbering:none)
  show table.cell:set par(leading:15.6pt,spacing:6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:none
  show footnote:f=>[#h(.2em) (#f.body)]
  let table-body(b)=context{
    let owner=here()
    counter("gw-table-note").update(0)
    {
      show footnote:f=>{
        counter("gw-table-note").step()
        context {
          let mark=numbering("a",counter("gw-table-note").get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<gw-table-note>#super(mark)]
        }
      }
      b
    }
    context for m in query(<gw-table-note>).filter(m=>m.value.owner==owner){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{p.captions}
      if p.note!=none{block(p.note)}
    }else{oni-figure-layout(p)}
  })
  let section(t,k,required:false)=if present(k) or required{heading(numbering:none,t);s(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:15.6pt,sticky:true,strong(meta.title))}
    if named{
      let contacts=people.filter(a=>a.at("corresponding",default:false))
      let fallback=people.find(a=>has(a.at("email",default:"")))
      if contacts.len()==0 and fallback!=none{contacts=(fallback,)}
      for a in people{
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
        let details=units+("department","location","address","present_address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
        if a in contacts{details.push("Corresponding author")}
        block(width:100%,[#a.name#if details.len()>0{[: #details.join("; ")]}])
      }
      section("Contact details","contact-details")
    }
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if present("body") or has(get("impact_statement")){
      heading(numbering:none)[Article Impact Statement]
      get("impact_statement")
      parbreak()
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let cover()=if named{
    heading(numbering:none)[Cover letter]
    title()
    s("cover-letter")
    section("Suggested reviewers","reviewer-suggestions")
  }
  let graphical()={
    heading(numbering:none)[Graphical abstract]
    {
      show figure.where(kind:image):f=>f.body
      s("graphical-abstract")
    }
    s("graphical-summary")
  }
  let supplement()={
    heading(numbering:none)[Supporting information]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement-description")
    s("supporting-information")
    s("supplement")
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body]))
    s("appendix")
  }
  let collect(b)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<gw-art>])
    }
    show selector(table).or(figure.where(kind:table)).or(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote,footnote):none
    pdf.artifact(b)
  }
  let art(legends:false)=context{
    for (i,x) in query(<gw-art>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{if x.n!=none{block([Figure #x.n])};align(center,x.body)}
      if legends{
        if x.n!=none or x.title!=none{block([#strong[Figure #x.n.] #if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none{x.footnotes}
      }
    }
    if legends{s("figure-legends")}
  }
  if mode=="title"{title();abstract();return}
  if mode=="cover"{cover();return}
  if mode=="graphical"{graphical();return}
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","legends"){collect({s("body");s("figures");s("tables");appendix()});art(legends:mode=="legends");return}
  title();abstract()
  let ai=field("ai-declaration")
  let nodes=if present("body"){s("body").at("children",default:(s("body"),))}else{()}
  let mi=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","methodology"))
  let stop=if mi==none{none}else{let next=nodes.slice(mi+1).position(n=>n.func()==heading and n.depth==1);if next==none{nodes.len()}else{mi+1+next}}
  for (i,n) in nodes.enumerate(){if present(ai) and stop!=none and i==stop{section("AI disclosure",ai)};n}
  if present(ai) and stop==nodes.len(){section("AI disclosure",ai)}
  s("tables");s("figures")
  section("Additional figure legends","figure-legends")
  appendix()
  if present(ai) and stop==none{
    heading(numbering:none)[Acknowledgments]
    if named{s("acknowledgements");parbreak()}
    section("AI disclosure",ai)
  }else if named{section("Acknowledgments","acknowledgements")}
  if named{section("Funding","funding")}
  section("Data accessibility statement",field("data-availability"))
  section("Conflict of interest",field("conflicts"))
  refs()
  let supp=present("supplement") or present("supporting-information") or present("supplement-description")
  let ga=present("graphical-abstract") or present("graphical-summary")
  if mode=="complete"{
    if supp{pagebreak(weak:true);supplement()}
    if ga{pagebreak(weak:true);graphical()}
    if named and (present("cover-letter") or present("reviewer-suggestions")){pagebreak(weak:true);cover()}
  }else{
    if supp{block([Supporting information is supplied separately.])}
    if ga{block([Graphical abstract is supplied separately.])}
    if named and (present("cover-letter") or present("reviewer-suggestions")){block([Cover letter is supplied separately.])}
  }
}
