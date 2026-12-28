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
  set page(paper:"us-letter",margin:1in,footer:context align(center,text(size:11pt,[Page #counter(page).display("1") of #counter(page).final().first()])),footer-descent:28%)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,first-line-indent:(amount:14.2pt,all:true),justify:true)
  let heading-numbering(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:heading-numbering)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>align(center,smallcaps(it))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt)
  show heading.where(level:5):set text(size:11pt)
  show heading.where(level:6):set text(size:11pt)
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
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.caption:set text(size:11pt)
  if has(title){block(width:100%,below:24pt,align(center,text(size:24pt,hyphenate:false,title)))}
  if has(s("abstract")){
    block(above:0pt,below:6pt,{
      set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt)
      text(weight:"bold",[#emph[Abstract]—#s("abstract")])
    })
  }
  if meta.keywords_list.len()>0{
    block(below:6pt,text(weight:"bold",style:"italic",[#emph[Keywords]—#meta.keywords_list.join(", ")]))
  }
  if has(s("body")){s("body")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  sec("anonymous-acknowledgements","Acknowledgments")
  bib(size:11pt,lead:5pt,hang:1.5em)
}
