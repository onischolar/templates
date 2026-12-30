#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:19mm,top:36mm,bottom:19mm),columns:2)
  set columns(gutter:11pt)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,first-line-indent:(amount:11pt,all:true),leading:2.3pt,spacing:2.3pt)
  let nums(..a)={
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:11pt,weight:"regular")
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set align(center)
  show table:set text(size:9pt)
  set table(inset:2pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:3.6pt,spacing:6pt)
    align(center,block(above:14pt,below:12pt,text(size:17pt,weight:"bold",meta.title)))
    if authors.len()>0{
      align(center,text(size:12pt,authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join([, ],last:[ and ])))
      v(14pt)
    }
  }
  context place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
  if authors.len()>0{
    let details=authors.map(a=>{
      let vals=(a.at("department",default:""),units(a).join("; "),a.at("location",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(has)
      if vals.len()>0{[#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}: #vals.join("; ")]}else{[]}
    }).filter(has)
    if details.len()>0 or has(s("title-note")) or has(s("author-note")){
      footnote(numbering:n=>none,{set text(hyphenate:false);details.join(parbreak());s("title-note");s("author-note")})
      counter(footnote).update(0)
    }
  }
  if has(s("abstract")){block(above:4pt,below:10pt,{
    set text(size:10pt,weight:"bold")
    set par(first-line-indent:(amount:11pt,all:true),leading:2pt)
    [#emph[Abstract]—#s("abstract")]
  })}
  if meta.keywords_list.len()>0{block(above:4pt,below:8pt,text(size:10pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.join(", ")]))}
  oni-run-in-headings(s("body"),levels:(3,4))
  s("figures");s("tables");s("figure-legends")
  if has(s("appendix")){
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let ack=s(if blind{"anonymous-acknowledgements"}else{"acknowledgements"})
  if has(ack){heading(numbering:none)[Acknowledgment];ack}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
  }
}
