#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let sec(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
  }
  let bib(size:9pt,lead:3pt,hang:1.5em)={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false)[References]
      if has(s("bibliography")){
        render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:hang)
      }else{s("bib_manual")}
    }
  }
  let title=m("title")
  set document(title:if has(title){title}else{none},author:())
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"regular")
  show heading:set block(above:16pt,below:9pt,sticky:true)
  show heading.where(level:1):it=>block(width:100%,sticky:true,{
    show regex("[a-z]+"):x=>text(size:.8em,upper(x.text))
    it
  })
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt,style:"italic")
  show heading.where(level:6):set text(size:11pt,style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:12pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  if has(title){block(width:100%,below:9pt,align(center,text(size:16pt,weight:"bold",title)))}
  sec("abstract","Abstract")
  if has(s("body")){s("body")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if has(s("anonymous-acknowledgements")) or (not meta.is_blind and has(s("acknowledgements"))) or has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    // Digest technical-review anonymity: any AI-use acknowledgement can be entered in a separate anonymized note.
    if has(s("anonymous-acknowledgements")) or (not meta.is_blind and has(s("acknowledgements"))){
      heading(numbering:none,outlined:false)[Acknowledgments]
      if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
      if has(s("anonymous-acknowledgements")){parbreak();s("anonymous-acknowledgements")}
    }
    bib(size:12pt,lead:15.6pt,hang:1.5em)
  }
}