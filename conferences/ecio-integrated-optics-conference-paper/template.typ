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
      heading(numbering:"1.",outlined:false)[References]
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
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0.2in,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:9pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:5pt)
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
  if has(title){block(width:100%,below:12pt,align(center,text(size:18pt,weight:"bold",title)))}
  if authors.len()>0{
    block(width:100%,below:4pt,align(center,text(size:10pt,weight:"bold",names)))
    for (i,u) in units.enumerate(){align(center,text(size:8pt,style:"italic",[#super(str(i+1)) #u]))}
    for a in primary{align(center,text(size:8pt,style:"italic",a.email))}
  }
  if has(s("abstract")){
    block(above:9pt,below:12pt,inset:(x:0.5in),{
      set par(first-line-indent:0pt,justify:true)
      [#strong[Abstract:] #s("abstract") ©#m("copyright_year",d:"2027") The Author(s).]
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,[ #strong[Keywords:] #meta.keywords_list.join(", ") ])}
  if has(s("body")){s("body")}
  s("figures")
  s("tables")
  if has(s("conclusion")){heading(numbering:"1.")[Conclusions];s("conclusion")}
  let appendices()=if has(s("appendix")){
    let mat=s("appendix")
    let pieces=mat.at("children",default:(mat,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,text(weight:"bold",[Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  bib(size:8pt,lead:1.2pt,hang:0pt)
  appendices()
  sec("supplementary",[Supplementary material])
}
