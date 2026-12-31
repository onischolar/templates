#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let mode=g("document_part",d:"complete")
  let rebuttal=mode=="rebuttal"
  let supp=mode=="supplement"
  let blind=meta.is_blind or rebuttal
  let named=not blind
  let authors=if named{meta.authors}else{()}
  let serif=("Palatino",)+latin-serif
  let sans=("Helvetica",)+latin-sans
  let year=if has(g("meeting_year")){[ #g("meeting_year")]}else{[]}
  let paperid=if has(g("paper_id")){[ #g("paper_id")]}else{[]}
  let line-mode=g("line_numbers",d:"auto")
  let lines=line-mode=="on" or (line-mode=="auto" and blind and not supp)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:48pt,top:48pt,bottom:48pt),columns:2,numbering:none,
    header:context {
      set text(font:sans,size:7pt)
      set par(first-line-indent:0pt)
      grid(columns:(1fr,auto),if blind{[ANONYMOUS ICCP#year SUBMISSION ID#paperid]}else{[]},counter(page).display("1"))
    },header-ascent:14pt)
  set columns(gutter:12pt)
  set text(font:serif,size:9.5pt,top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:2.04pt,spacing:2.04pt,first-line-indent:(amount:9.5pt,all:true))
  set heading(numbering:"1.1.1")
  show heading:set text(font:sans,size:9.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:3pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:1):h=>{
    show regex("[a-z]+"):x=>text(size:.8em,upper(x.text))
    h
  }
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(font:sans,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true,below:3pt)
  show table:set text(size:8pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:2.4pt)
    block(width:100%,below:8pt,align(center,text(font:sans,size:if rebuttal{12pt}else{24pt},weight:if rebuttal{"bold"}else{"regular"},meta.title)))
    if not supp and not rebuttal {
      if blind and has(g("paper_id")){align(center,text(font:sans,size:11pt,[Paper ID#paperid]))}
      if named and authors.len()>0{align(center,text(font:sans,size:11pt,authors.map(a=>a.name).join([, ],last:[ and ])))}
      if has(s("abstract")) {
        block(width:100%,above:14pt,below:8pt,pad(x:20pt,{
          set text(font:sans,size:8pt)
          set par(justify:true,first-line-indent:0pt,leading:2.35pt,spacing:2.35pt)
          [#strong[Abstract]—#s("abstract")]
        }))
      }
      if meta.keywords_list.len()>0{
        block(width:100%,above:5pt,below:10pt,pad(x:20pt,text(font:sans,size:8pt,[#strong[Index Terms]—#meta.keywords_list.sorted(key:x=>lower(x)).join(", ")])))
      }
    }
  }
  place(top+left,scope:"parent",float:true,clearance:9pt,block(width:100%,front))
  if not supp and not rebuttal{
    let affiliation(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup().join("; ")
    let notes=authors.map(a=>{let u=affiliation(a);let e=a.at("email",default:"");if has(u) or has(e){[#a.name#if has(u){[, #u]}#if has(e){[. Email: #link("mailto:"+e,e)]}]}}).filter(has)
    if blind{footnote(numbering:n=>none,[This paper is under review for ICCP#year and the PAMI special issue on computational photography. Do not distribute.]);counter(footnote).update(0)}
    else if notes.len()>0{footnote(numbering:n=>none,notes.join(parbreak()));counter(footnote).update(0)}
  }
  set par.line(numbering:n=>text(font:sans,size:5pt,str(n)),number-clearance:15pt,numbering-scope:"document") if lines
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let appendices()={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if rebuttal {
    if has(s("rebuttal")){s("rebuttal")}
    else{slots.body}
    if has(s("appendix")){block(above:5pt,text(style:"italic")[Appendix omitted from the rebuttal. Select Separate supplement or Complete proof to inspect it.])}
  }else if supp{
    if has(s("appendix")){appendices()}
  }else{
    slots.body
    if has(s("rebuttal")){block(above:5pt,text(style:"italic")[Reviewer response is not in this paper. Select Anonymous rebuttal to export the response.])}
    if mode=="complete" and has(s("appendix")){appendices()}
    else if has(s("appendix")){block(above:5pt,text(style:"italic")[Appendix not included in this main paper. Select Separate supplement to export it, or Complete proof to inspect the entire manuscript.])}
    if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
    if has(s("ai-use")){heading(numbering:none)[AI Use Disclosure];s("ai-use")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt)
  }
  if named and not supp and not rebuttal and has(s("author-bio")){heading(numbering:none)[Author Biographies];s("author-bio")}
}
