#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:6pt)
  show heading: set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading: set text(size:11pt,weight:"bold")
  set heading(numbering:none)
  set figure(gap:6pt)
  show figure.caption: set block(width:100%,sticky:true)
  if has(meta.title){block(width:100%,below:8pt,sticky:true,text(size:12pt,meta.title))}
  if authors.len()>0{
    heading[Authors]
    block(width:100%,authors.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]).join([, ]))
    if units.len()>0{block(units.enumerate().map(pair=>[#super(str(pair.at(0)+1))#pair.at(1)]).join([; ]))}
  }
  if not meta.is_blind and has(s("conflicts")){heading[Disclosures];s("conflicts")}
  if has(s("abstract")) or has(s("body")) {
    heading[Abstract]
    if has(s("abstract")) { s("abstract") }
    if has(s("body")) { s("body") }
  }
  if has(s("pictures")){s("pictures")}
  if not meta.is_blind and has(s("funding")){heading[Support];s("funding")}
  if meta.keywords_list.len()>0{heading[Keywords];meta.keywords_list.join(", ")}
  if has(s("bibliography")){heading[References];render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:6pt)}
  else if has(s("bib_manual")){heading[References];s("bib_manual")}
}
