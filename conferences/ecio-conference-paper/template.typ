#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.words
      block(width:100%,sticky:true,below:5pt,p.captions)
      p.body
    }else{
      p.body
      block(width:100%,above:5pt,p.captions)
    }
    if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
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
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{
    let v=u.at("name_en",default:"")
    if has(v){v}else{u.at("name",default:"")}
  }).filter(has).dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let rank(a)=affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let names=authors.map(a=>[#a.name#if has(rank(a)){super(rank(a))}]).join(", ",last:" and ")
  let contacts=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
  let primary=if contacts.len()>0{contacts}else{authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
  set document(title:if has(title){title}else{none},author:authors.map(a=>a.name))
  set page(paper:if m("paper_size",d:"a4")=="a4"{"a4"}else{"us-letter"},margin:1in,numbering:none)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:2pt,spacing:2pt,first-line-indent:0.2in,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:9pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:7pt)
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
  show figure.caption.where(position:bottom):set text(size:10pt)
  show figure.caption.where(position:top):set text(size:10pt)
  if has(title){block(width:100%,below:12pt,{set par(justify:false,first-line-indent:0pt);align(center,text(size:18pt,weight:"bold",title))})}
  if authors.len()>0{
    set par(justify:false,first-line-indent:0pt)
    block(width:100%,below:4pt,align(center,text(size:10pt,weight:"bold",names)))
    for (i,u) in units.enumerate(){align(center,text(size:8pt,style:"italic",[#super(str(i+1)) #u]))}
    for a in primary{align(center,text(size:8pt,style:"italic",a.email))}
    {
      for a in authors{
        let parts=("department","location","address","present_address","note").map(k=>a.at(k,default:"")).filter(has)
        if parts.len()>0{align(center,text(size:8pt,style:"italic",[#a.name: #parts.join(", ")]))}
      }
    }
  }
  if has(s("abstract")){
    block(above:9pt,below:12pt,inset:(x:0.5in),{
      set par(first-line-indent:0pt,justify:true)
      [#strong[Abstract:] #s("abstract")]
    })
  }
  if has(m("copyright_notice")) and not meta.is_blind{block(width:100%,below:7pt,align(center,text(size:10pt,m("copyright_notice"))))}
  if meta.keywords_list.len()>0{block(above:3pt,below:3pt,text(size:9pt,[#strong[Keywords:] #meta.keywords_list.join(", ")]))}
  if has(s("body")){s("body")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if not meta.is_blind{sec("acknowledgements","Acknowledgments")}
  bib(size:8pt,lead:3pt,hang:0pt)
}
