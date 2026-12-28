#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let slots={
    let out=slots
    for (k,safe) in (("consent","consent-blind"), ("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
 show: oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let author-name(a)={let en=a.at("name_en",default:"");if en not in ("",none){en}else{a.name}}
 let unit-name(u)={let en=u.at("name_en",default:"");if en not in ("",none){en}else{u.name}}
 let units=authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(u=>u not in ("",none)).dedup()
 let review=get("layout",default:"compact")=="review"
 let separate=get("title_page",default:"integrated")=="separate"
 let font=if review{latin-serif}else{latin-sans}
 let size=if review{12pt}else{11pt}
 let leading=if review{18pt}else{3.9pt}
 let gap=if review{18pt}else{9.9pt}
 set document(title:meta.title,author:authors.map(author-name))
 set page(paper:"us-letter",margin:if review{1in}else{(left:.65in,right:.65in,top:.75in,bottom:.75in)},header:none,footer:context align(right,counter(page).display("1")),numbering:none)
 set text(font:font,size:size,top-edge:.8em,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:if review{.25in}else{0pt},justify:false,leading:leading,spacing:gap)
 set heading(numbering:none)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading:set text(weight:"bold",size:size)
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):set text(style:"italic",weight:"regular")
 let major(b)=heading(level:1,numbering:none,b)
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 set figure(numbering:"1",gap:7pt)
 set figure.caption(separator:[. ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure:set block(above:gap,below:gap)
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
 set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:gap,below:gap)
 show footnote.entry:set text(size:10pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set footnote.entry(clearance:15pt,gap:4pt)
 {
  set par(first-line-indent:0pt,leading:leading,spacing:gap)
  block(width:100%,below:gap,align(if review{center}else{left},text(size:if review{14pt}else{13pt},weight:"bold",meta.title)))
  if authors.len()>0{
   block(width:100%,below:gap,align(if review{center}else{left},{
    for (i,a) in authors.enumerate(){
     if i>0{[, ]}
     author-name(a)
     let ns=a.affiliation_list.map(u=>units.position(s=>s==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
     if ns.len()>0{super(ns.join(","))}
    }
   }))
   for (i,u) in units.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
   let idx=get("corresponding_index",default:none)
   if idx!=none and idx>=1 and idx<=authors.len(){
    let a=authors.at(int(idx)-1)
    block(width:100%,below:gap,[*Correspondence:* #author-name(a)#if a.at("email",default:"") not in ("",none){[ (#a.email)]}])
   }else{
    for a in authors{if a.at("email",default:"") not in (none,""){block(width:100%,below:4pt,[#author-name(a): #a.email])}}
   }
  }
  if get("short_title") not in ("",none){[*Short title:* #get("short_title")];parbreak()}
  if get("word_count",default:none)!=none{[*Word count:* #get("word_count")];parbreak()}
  if separate and has("abstract"){pagebreak(weak:true)}
  if has("abstract"){major[Abstract];slots.abstract;parbreak()}
  if get("keywords") not in ("",none){[*Keywords:* #get("keywords")];parbreak()}
 }
 if separate and has("body"){pagebreak(weak:true)}
 slots.at("body",default:[])
 if has("ethics"){major[Ethics Approval];slots.ethics}
 if has("consent"){major[Consent];slots.consent}
 if get("trial_registration") not in ("",none){major[Trial Registration];get("trial_registration")}
 if has("reporting-guidelines"){major[Reporting Guidelines];slots.at("reporting-guidelines")}
 if has("data-availability"){major[Data Availability];slots.at("data-availability")}
 if has("code-availability"){major[Code Availability];slots.at("code-availability")}
 if not meta.is_blind and has("author-contributions"){major[Author Contributions];slots.at("author-contributions")}
 if not meta.is_blind and has("funding"){major[Funding];slots.funding}
 if not meta.is_blind and has("competing-interests"){major[Competing Interests];slots.at("competing-interests")}
 if not meta.is_blind and has("acknowledgements"){major[Acknowledgments];slots.acknowledgements}
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
  major[References]
  render-bib(slots.at("bibliography",default:[]),size:size,hanging-indent:1.5em,leading:leading,entry-spacing:gap)
 }
 if has("appendix"){major[Supplementary Material];slots.appendix}
}
