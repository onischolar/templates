#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let formatted-reference(s)={
  let parts=s.split("*")
  if calc.odd(parts.len()){
    for (i,v) in parts.enumerate(){if calc.odd(i){emph(v)}else{v}}
  }else{s}
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k,default:"")=meta.at(k,default:default)
  let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
  let authors=if meta.is_blind {()}else{meta.authors}
  let author-name(a)={let en=a.at("name_en",default:"");if en in (none,""){a.name}else{en}}
  let unit-name(u)={let en=u.at("name_en",default:"");if en in (none,""){u.name}else{en}}
  let units=authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(u=>u not in ("",none)).dedup()
  set document(title:meta.title,author:authors.map(author-name))
  set page(paper:"us-letter",margin:1in,numbering:none,footer:context align(right,counter(page).display("1")))
  set text(font:latin-serif,size:12pt,top-edge:0.8em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,justify:false,leading:18pt,spacing:18pt)
  set heading(numbering:if get("headings",default:"unnumbered")=="numbered"{"1.1"}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:31.8pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
  let major(body)=heading(level:1,numbering:none,body)
  show quote.where(block:true):q=>block(width:100%,inset:(x:0.4in),{q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  show raw:set text(size:12pt)
  set figure(numbering:"1",gap:18pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    set figure.caption(position:top)
    show block:set block(breakable:true)
    block(width:6.33in,breakable:true,f)
  }
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:18pt,below:18pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(align:left+top,fill:none,inset:(x:4pt,y:9pt),stroke:(_,y)=>(top:if y==0{0.8pt},bottom:if y==0{0.5pt}))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:18pt,spacing:18pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:18pt,below:18pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:18pt,spacing:18pt)
  show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
  set footnote.entry(clearance:18pt,gap:18pt)

  // Separate title leaf; all manuscript components use twelve point type.
  block(width:100%,below:18pt,text(weight:"bold",meta.title))
  if authors.len()>0 {
    block(width:100%,below:18pt,{
      for (i,a) in authors.enumerate(){
        if i>0 {[, ]}
        author-name(a)
        let nums=a.affiliation_list.map(u=>units.position(v=>v==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
        if nums.len()>0 {super(nums.join(","))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%,above:0pt,below:18pt)[#super(str(i+1)) #u]}
    for a in authors {
      let email=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      if email not in ("",none) or orcid not in ("",none) {
        [#author-name(a)#if email not in ("",none){[: #email]}#if orcid not in ("",none){[; ORCID: #orcid]}]
        parbreak()
      }
    }
  }
  if get("short_title") not in ("",none){[*Running title:* #get("short_title")];parbreak()}
  if authors.len()>0 {
    let i=get("corresponding_index",default:none)
    let mails=authors.enumerate().filter(((n,a))=>a.at("email",default:none) not in (none,""))
    let chosen=if i!=none and i>=1 and i<=authors.len(){authors.at(int(i)-1)}else if mails.len()==1{mails.first().last()}else{none}
    if chosen!=none {
      [*Corresponding author:* #author-name(chosen)#if chosen.at("email",default:"") not in ("",none){[, #chosen.email]}]
      parbreak()
      if get("correspondence_address") not in ("",none){get("correspondence_address");parbreak()}
    }
  }
  else if not meta.is_blind and get("correspondence_address") not in ("",none) {
    [*Corresponding author:* #get("correspondence_address")]
    parbreak()
  }
  if has("abstract") or has("body") or has("bibliography") or slots.at("bib_entries",default:()).len()>0 or get("keywords") not in ("",none) {pagebreak(weak:true)}

  if has("abstract"){major[Abstract];{set par(spacing:31.8pt);slots.abstract};parbreak()}
  if get("keywords") not in ("",none){[*Keywords:* #get("keywords")];parbreak()}
  counter(heading).update(0)
  set par(spacing:31.8pt)
  slots.at("body",default:[])
  if has("summary-points"){major[Summary Points];slots.at("summary-points")}
  if has("future-issues"){major[Future Issues];slots.at("future-issues")}
  if not meta.is_blind and has("disclosure"){major[Disclosure Statement];slots.disclosure}
  if not meta.is_blind and has("funding"){major[Funding];slots.funding}
  if not meta.is_blind and has("acknowledgements"){major[Acknowledgments];slots.acknowledgements}
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0 {
    major[Literature Cited]
    let overrides=get("reference_text").split("\n").map(l=>l.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
    let entries=slots.at("bib_entries",default:())
    if entries.len()>0 and overrides.len()>0{
      let items=entries.map(e=>{
        let o=overrides.find(v=>v.first()==e.key)
        if o!=none{e.insert("body",formatted-reference(o.last()))}
        e
      })
      render-bib(slots.at("bib_manual", default: none),size:12pt,hanging-indent:1.5em,leading:18pt,entry-spacing:18pt)
      oni-bib-default(mode:"hanging",entries:items,hanging-indent:1.5em,leading:18pt,entry-spacing:18pt)
    }else{render-bib(slots.at("bibliography",default:[]),size:12pt,hanging-indent:1.5em,leading:18pt,entry-spacing:18pt)}
  }
  if has("terms-definitions"){major[Terms and Definitions];slots.at("terms-definitions")}
  if has("reference-annotations"){major[Reference Annotations];slots.at("reference-annotations")}
  if has("related-resources"){major[Related Resources];slots.at("related-resources")}
  if has("sidebar"){major[Sidebar];slots.sidebar}
  if has("appendix"){major[Appendix];slots.appendix}
  if has("figure-legends"){pagebreak(weak:true);major[Figure Captions];slots.at("figure-legends")}
  if has("tables"){pagebreak(weak:true);slots.tables}
  if has("figures"){pagebreak(weak:true);slots.figures}
}
