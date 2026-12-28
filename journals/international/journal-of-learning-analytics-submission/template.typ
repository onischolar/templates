#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let title=meta.title
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let sect(label,k)=if has(s(k)){heading(numbering:none,label);s(k)}
  set document(title:title,author:authors.map(a=>a.name))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):oni-raw-block
  set page(paper:"us-letter",margin:(x:19mm,y:23mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:15pt,all:true),leading:3pt,spacing:3pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(font:latin-sans,size:10pt,weight:"bold")
  show heading:set block(width:100%,above:9pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,fill:luma(225),inset:(x:4pt,y:3pt),above:9pt,below:5pt,sticky:true,{
    set text(font:latin-sans,size:12pt,weight:"bold")
    h
  })
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show figure.caption:set text(size:10pt)
  show footnote.entry:set text(size:8pt)
  if has(title){block(width:100%,below:8pt,sticky:true,text(font:latin-sans,size:20pt,weight:"bold",title))}
  if authors.len()>0{block(width:100%,below:12pt,{set text(font:latin-sans,size:12pt);authors.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join(", ")})}
  if has(s("abstract")){block(width:100%,below:9pt,{set text(font:latin-sans,size:10pt);set par(first-line-indent:0pt,justify:true);strong[Abstract] ;linebreak();s("abstract")})}
  if has(s("notes-for-practice")){block(width:100%,fill:luma(232),stroke:.5pt,inset:5pt,above:5pt,below:7pt,breakable:true,{set text(font:latin-sans,size:10pt);set par(first-line-indent:0pt,justify:false);strong[Notes for Practice];linebreak();s("notes-for-practice")})}
  if meta.keywords_list.len()>0{block(width:100%,below:8pt,{set text(font:latin-sans,size:10pt);strong[Keywords:] ;[ #meta.keywords_list.join(", ")]})}
  if authors.len()>0{block(width:100%,below:12pt,{set text(font:latin-sans,size:8pt,style:"italic");set par(first-line-indent:0pt,justify:false);for (i,a) in authors.enumerate(){let email=a.at("email",default:"");let orcid=a.at("orcid",default:"");[#super(str(i+1)) #a.name#if has(aff(a)){[, #aff(a)]}#if has(email){[, #link("mailto:"+email,email)]}#if has(orcid){[, ORCID: #orcid]}];linebreak()}})}
  slots.body
  if named{sect([Acknowledgements],"acknowledgements");sect([Funding],"funding");sect([Conflicts of Interest],"conflicts")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    slots.at("bib_manual",default:none)
    if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:15pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      slots.appendix
    }
  }
}
