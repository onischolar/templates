#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,"",[],[ ],())
  let g(k,d:"") = meta.at(k,default:d)
  let names = if meta.is_blind { () } else { meta.authors.map(a=>a.name) }
  let name = names.join(", ")
  let title = g("title")
  let mode = g("output_part",d:"full")
  let kind = g("document_kind",d:"master")
  let worklabel = if kind=="doctoral"{[dissertation]}else if kind=="specialist"{[specialist project]}else{[thesis]}
  let degree = g("degree_name")
  let style = g("typeface",d:"calibri")
  let basefont = if style=="times"{("Times New Roman",)+latin-serif}else if style=="arial"{("Arial",)+latin-sans}else if style=="courier"{("Courier New",)+mono-stack}else{("Calibri",)+latin-sans}
  let lead = if g("line_spacing",d:"2")=="1.5"{8.7pt}else{15.6pt}
  let work = ("body","abstract","abstract-en","dedication","acknowledgements","preface","abbreviations","bibliography","bib_manual","appendix","vita").any(has)
  let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
  let is-top(c)=c.func()==heading and {let l=c.fields().at("level",default:auto);if l==auto{c.fields().at("depth",default:1)==1}else{l==1}}
  let body=if has("body"){seq(s("body"))}else{()}
  let app=if has("appendix"){seq(s("appendix"))}else{()}
  let folio-align=if g("folio",d:"center")=="right"{right+bottom}else{center+bottom}
  set document(title:if title in (none,"",[]){[Thesis]}else{title},author:names)
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    context {
      let fs=query(selector(figure.where(kind:table)).before(here()))
      if fs.len()>0{
        let f=fs.last()
        let n=counter(figure.where(kind:table)).at(f.location()).first()
        align(left,pad(bottom:4pt,[Table #n (continued)]))
      }
    }
  },table-align:left)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set text(font:basefont,size:12pt,lang:"en",fill:black,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let titleblock(content,leading:lead)=block(width:100%,{
    set text(size:12pt,weight:"regular",style:"normal")
    set par(first-line-indent:0pt,leading:leading,spacing:leading)
    align(center,content)
  })
  let sign-row(label)=block(width:100%,breakable:false,{
    v(30pt)
    align(center,line(length:2.5in,stroke:.5pt))
    v(3pt)
    titleblock(label,leading:2pt)
  })
  let signature-pages()={
    v(24pt)
    titleblock(upper(title),leading:2pt)
    v(24pt)
    titleblock([BY],leading:2pt)
    v(22pt)
    titleblock(upper(name),leading:2pt)
    v(28pt)
    titleblock(upper([#worklabel APPROVED:]),leading:2pt)
    let n=int(g("committee_count",d:"4"))
    sign-row([Chair, Advisory Committee])
    for _ in range(n - 1){sign-row([Member, Advisory Committee])}
    sign-row([Dean, Graduate School])
    pagebreak()
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    [STATEMENT OF PERMISSION TO USE]
    parbreak()
    if has("permission"){s("permission")}else{
      [In presenting this #worklabel in partial fulfillment of the requirements for a #degree degree at Eastern Kentucky University, I agree that the Library shall make it available to borrowers under rules of the Library. Brief quotations from this document are allowable without special permission, provided that accurate acknowledgements of the source are made. Permission for extensive quotation from or reproduction of this document may be granted by my major professor. In their absence, by the Head of Interlibrary Services when, in the opinion of either, the proposed use of the material is for scholarly purposes. Any copying or use of the material in this document for financial gain shall not be allowed without my written permission.]
    }
    v(24pt)
    [Signature:]
    v(44pt)
    align(left,line(length:2.8in,stroke:.5pt))
    v(30pt)
    [Date: #g("sign_date")]
  }
  if mode=="signature" or (work and mode=="full"){signature-pages()}
  if mode!="signature"{
    if work and mode=="full"{pagebreak()}
    v(96pt)
    titleblock(upper(title),leading:12pt)
    if work{
      v(29pt)
      titleblock([BY])
      v(29pt)
      titleblock(upper(name))
      v(60pt)
      titleblock([Submitted to the Faculty of the Graduate School of#linebreak()Eastern Kentucky University#linebreak()in partial fulfillment of the requirements for the degree of])
      v(24pt)
      titleblock(upper(degree))
      if g("date")!=""{v(12pt);titleblock(g("date"))}
      pagebreak()
      set page(numbering:"i",number-align:folio-align)
      counter(page).update(2)
      v(128pt)
      let cy=g("copyright_year",d:g("date"))
      let years=cy.matches(regex("[0-9]{4}"))
      if years.len()>0{cy=years.last().text}
      titleblock([© Copyright by #upper(name) #cy#linebreak()All Rights Reserved.],leading:2pt)
      pagebreak(weak:true)
      let prelim(n,c)={
        titleblock(n)
        v(lead)
        c
        pagebreak(weak:true)
      }
      if has("dedication") and not meta.is_blind{prelim([DEDICATION],s("dedication"))}
      if has("acknowledgements") and not meta.is_blind{prelim([ACKNOWLEDGEMENTS],s("acknowledgements"))}
      if has("abstract") or has("abstract-en"){
        prelim([ABSTRACT],{
          if has("abstract"){s("abstract")}
          if has("abstract-en") and (not has("abstract") or s("abstract-en")!=s("abstract")){
            if has("abstract"){parbreak()}
            s("abstract-en")
          }
          let kw=g("keywords",d:"")
          if kw not in (none,"",(),[],[ ]){
            parbreak()
            [Keywords: #kw]
          }
        })
      }
      if has("preface"){prelim([PREFACE],s("preface"))}
      if has("body") or has("appendix"){
        titleblock([TABLE OF CONTENTS])
        v(lead)
        grid(columns:(1fr,auto),align:(left,right),[CHAPTER],[PAGE])
        {
          set par(first-line-indent:0pt,leading:lead,spacing:3pt)
          show outline.entry:e=>block(above:if e.level==1{lead}else{0pt},below:0pt,sticky:e.level==1,e)
          outline(title:none,depth:3,indent:.25in)
        }
        pagebreak(weak:true)
        for (k,h,l) in ((table,[LIST OF TABLES],[TABLE]),(image,[LIST OF FIGURES],[FIGURE])){
          context {
            let target=figure.where(kind:k,outlined:true)
            if query(target).len()>=5{
              titleblock(h)
              v(lead)
              grid(columns:(1fr,auto),align:(left,right),l,[PAGE])
              set par(first-line-indent:0pt,leading:lead,spacing:3pt)
              outline(title:none,target:target)
              pagebreak(weak:true)
            }
          }
        }
      }
      if has("abbreviations"){prelim([LIST OF ABBREVIATIONS],s("abbreviations"))}
      set page(numbering:"1",number-align:folio-align)
      counter(page).update(1)
      set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
      set heading(numbering:"I.")
      show heading:set text(size:12pt,weight:"regular",style:"normal")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading:set block(width:100%,above:2*lead+12pt,below:lead,sticky:true)
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:2*lead+12pt,sticky:true,align(center,[#if it.numbering!=none{counter(heading).display(it.numbering);[ ]}#it.body]))
      show heading.where(level:2):set text(weight:"bold")
      show heading.where(level:2):set align(center)
      show heading.where(level:2):set heading(numbering:none)
      show heading.where(level:3):set text(weight:"bold")
      show heading.where(level:3):set heading(numbering:none)
      show heading.where(level:4):set text(style:"italic")
      show heading.where(level:4):set heading(numbering:none)
      show heading.where(level:5):set text(style:"italic",weight:"regular")
      show heading.where(level:5):set heading(numbering:none)
      show heading.where(level:6):set text(weight:"regular")
      show heading.where(level:6):set heading(numbering:none)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      set figure(numbering:"1",gap:6pt)
      set figure.caption(separator:[. ])
      show figure:set block(above:24pt,below:24pt)
      show figure.caption:set text(size:12pt)
      show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      show figure.caption:set block(width:100%)
      show figure.caption:set align(left)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:table):set figure(supplement:[Table])
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:image):set figure(supplement:[Figure])
      set table(align:left+top,inset:(x:4pt,y:4pt))
      show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      set math.equation(numbering:"(1)")
      show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      show footnote.entry:set text(size:12pt)
      for node in body{if is-top(node){pagebreak(weak:true)};node}
      if has("bibliography") or has("bib_manual"){
        pagebreak(weak:true)
        heading(level:1,numbering:none,if g("reference_title")=="bibliography"{[Bibliography]}else{[References]})
        set par(first-line-indent:0pt,leading:2pt,spacing:lead)
        if has("bibliography"){render-bib(s("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:lead)}
        else{s("bib_manual")}
      }
      if has("appendix"){
        pagebreak(weak:true)
        align(center+horizon,[APPENDICES])
        pagebreak()
        counter(heading).update(0)
        {
          let afmt(n)=[Appendix #numbering("A",n):]
          set heading(numbering:afmt,supplement:[Appendix])
          show heading.where(level:1):set heading(numbering:afmt,supplement:[Appendix])
          let clean-heading(h)={
            let bits=seq(h)
            if bits.len()>=4 and bits.at(0).func()==text and bits.at(0).text=="Appendix" and bits.at(1).func()==text and bits.at(1).text==":" and bits.at(2)==[ ]{bits.slice(3).join()}else{h}
          }
          show heading.where(level:1):it=>align(center+horizon,[#counter(heading).display(afmt) #clean-heading(it.body)])
          let a=if app.any(is-top){app}else{(heading(level:1,[Supplementary material]),)+app}
          for node in a{
            if is-top(node){
              pagebreak(weak:true)
              node
              pagebreak()
              titleblock([#context counter(heading).display(afmt) #clean-heading(node.body)])
              v(lead)
            }else{node}
          }
        }
      }
      if has("vita") and not meta.is_blind{
        pagebreak(weak:true)
        heading(level:1,numbering:none,[Vita])
        s("vita")
      }
    }
  }
}
