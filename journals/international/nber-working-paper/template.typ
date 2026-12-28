#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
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
 let name(a)={let en=a.at("name_en",default:"");if en not in ("",none){en}else{a.name}}
 let unit(u)={let en=u.at("name_en",default:"");if en not in ("",none){en}else{u.name}}
 let number=get("working_paper_number")
 let issued=not meta.is_blind and get("series_stage")=="issued" and number not in ("",none) and number.match(regex("^[0-9]+$"))!=none
 let hasmain=has("body") or has("bibliography") or slots.at("bib_entries",default:()).len()>0 or has("appendix")
 set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:authors.map(name))
 set text(font:latin-serif,size:12pt,top-edge:.8333em,bottom-edge:0pt,lang:"en")
 set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
 set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
 let centerline(b)=block(width:100%,align(center,b))
 if issued{
  centerline[NBER WORKING PAPER SERIES]
  v(86pt)
  centerline(upper(meta.title))
  v(14pt)
  for a in authors{centerline(name(a))}
  v(14pt)
  centerline[Working Paper #number]
  centerline(link("https://www.nber.org/papers/w"+number))
  v(28pt)
  centerline[NATIONAL BUREAU OF ECONOMIC RESEARCH]
  centerline[1050 Massachusetts Avenue]
  centerline[Cambridge, MA 02138]
  if get("issue_date") not in ("",none){centerline(get("issue_date"))}
  if get("revision_date") not in ("",none){centerline[Revised #get("revision_date")]}
  v(1fr)
  if has("acknowledgements"){slots.acknowledgements;parbreak()}
  if has("funding"){slots.funding;parbreak()}
  if has("competing-interests"){slots.at("competing-interests");parbreak()}
  v(10pt)
  [NBER working papers are distributed for discussion and comment before peer review. The conclusions are those of the authors and do not represent positions of NBER.]
  if get("rights_notice") not in ("",none){v(10pt);get("rights_notice")}
  pagebreak(weak:true)
 }
 v(10pt)
 meta.title
 parbreak()
 if authors.len()>0{authors.map(name).join(", ");parbreak()}
 if issued{[NBER Working Paper No. #number];parbreak()}
 if get("issue_date") not in ("",none){get("issue_date");parbreak()}
 if get("revision_date") not in ("",none){[Revised #get("revision_date")];parbreak()}
 if get("jel_codes") not in ("",none){[JEL No. #get("jel_codes")];parbreak()}
 if has("abstract"){
  v(22pt)
  centerline(text(weight:"bold")[ABSTRACT])
  v(14pt)
  slots.abstract
 }
 if get("keywords") not in ("",none){v(10pt);[Keywords: #get("keywords")]}
 if authors.len()>0{
  v(25pt)
  let n=int(calc.ceil(authors.len()/2))
  let contact-column(xs)={
   for a in xs{
    block(width:100%,breakable:false,below:14pt,{
     name(a);parbreak()
     for u in a.affiliation_list{
      let s=unit(u)
      if s not in ("",none){s;parbreak()}
     }
     if a.at("email",default:"") not in ("",none){a.email}
    })
   }
  }
  grid(columns:(1fr,1fr),gutter:15pt,align:left+top,contact-column(authors.slice(0,n)),contact-column(authors.slice(n)))
 }
 if hasmain{
  pagebreak(weak:true)
  set page(paper:get("body_paper",default:"a4"),margin:(left:24mm,right:24mm,top:21mm,bottom:24mm),header:none,footer:context align(center,counter(page).display("1")),numbering:none)
  counter(page).update(1)
  set text(size:12pt,top-edge:.8em,bottom-edge:0pt)
  set par(first-line-indent:17.6pt,leading:14.4pt,spacing:14.4pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set block(above:14.4pt,below:14.4pt,sticky:true)
  show heading:set text(weight:"bold")
  show heading.where(level:1):set text(size:17pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:3):set text(size:12pt)
  let major(b)=heading(level:1,numbering:none,b)
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
  set figure(numbering:"1",gap:6pt)
  set figure.caption(position:top,separator:[. ])
  show figure:set block(above:24pt,below:24pt)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,c))
  show figure.where(kind:table):f=>{
   set figure.caption(position:top)
   show block:set block(breakable:true)
   block(width:100%,breakable:true,f)
  }
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:24pt,below:24pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
  set footnote.entry(clearance:20pt,gap:4pt)
  slots.at("body",default:[])
  if has("ethics"){major[Ethics Statement];slots.ethics}
  if has("data-availability"){major[Data Availability];slots.at("data-availability")}
  if has("code-availability"){major[Code Availability];slots.at("code-availability")}
  if not issued and not meta.is_blind and has("funding"){major[Funding];slots.funding}
  if not issued and not meta.is_blind and has("competing-interests"){major[Disclosure];slots.at("competing-interests")}
  if not issued and not meta.is_blind and has("acknowledgements"){major[Acknowledgments];slots.acknowledgements}
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
   major[References]
   render-bib(slots.at("bibliography",default:[]),size:12pt,hanging-indent:1.5em,leading:5pt,entry-spacing:6pt)
  }
  if has("appendix"){major[Supplemental Appendices];slots.appendix}
 }
}
