#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)

  set page(paper:"a4",margin:(top:25mm,bottom:30mm,left:30mm,right:30mm),header:none,footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:4mm,leading:1pt,spacing:1pt)
  set heading(numbering:"1.1")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  let head(it,tight:false,next-tight:false)=context{
    block(width:100%,above:if it.level==1{25pt}else if it.level==2{if tight{7pt}else{19pt}}else{13pt},
      below:if it.level==1{if next-tight{7pt}else{13pt}}else if it.level==2{7pt}else{1pt},sticky:true,{
        set text(size:11pt,weight:"regular",style:if it.level in (2,3){"italic"}else{"normal"})
        set par(justify:false,first-line-indent:0pt)
        let value=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(3pt)#it.body]}else{it.body}
        if it.level==1{upper(value)}else{value}
    })
  }
  show heading:it=>head(it)
  show:oni-figures
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:8pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
  show figure.caption:set align(left)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:12pt,below:24pt)
  set table(align:left+top,inset:3pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:t=>align(left,block(breakable:true,stroke:(bottom:.5pt),above:0pt,below:0pt,t))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):it=>pad(left:12mm,it)
  let short(a)={
    let bits=a.name.split(" ").filter(x=>x!="")
    let family=bits.at(-1,default:"")
    let given=bits.slice(0,calc.max(0,bits.len() - 1)).map(x=>upper(x.clusters().first())+".").join("")
    if given!=""{given+" "+family}else{family}
  }
  let front()={
    set par(justify:false,first-line-indent:0pt,leading:1pt,spacing:1pt)
    if has(meta.title){block(width:100%,text(size:16pt,meta.title));v(18pt)}
    if named and authors.len()>0{
      let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      for u in authors.map(unit).dedup(){
        let aa=authors.filter(a=>unit(a)==u)
        block(width:100%,{
          text(size:12pt,aa.map(short).join(", ",last:" & "))
          for f in u{linebreak();text(size:10pt,style:"italic",f)}
        })
        v(8pt)
      }
    }
  }
  layout(l=>{
    let f=front()
    let h=measure(f,width:l.width).height
    f
    if has(s("abstract")){v(calc.max(0pt,174pt - h))}
  })
  if has(s("abstract")){
    block(width:100%,{
      set par(first-line-indent:0pt)
      [ABSTRACT: #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,sticky:true,[Keywords: #meta.keywords_list.join(", ")])}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  if has(s("body")){
    let mat=s("body")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let relevant(x)=x.func() not in (parbreak, [ ].func(), (context none).func(), metadata) and x!=[]
    for (i,c) in parts.enumerate(){
      if c.func()==heading{
        let prev=parts.slice(0,i).rev().find(relevant)
        let next=parts.slice(i+1).find(relevant)
        let tight=c.at("depth",default:1)==2 and prev!=none and prev.func()==heading and prev.at("depth",default:1)==1
        let after=c.at("depth",default:1)==1 and next!=none and next.func()==heading and next.at("depth",default:1)==2
        {show heading:it=>head(it,tight:tight,next-tight:after);c}
      }else{c}
    }
  }
  s("tables");s("figures")
  if named{sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  sec("supplementary",[Supplementary material])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:24pt,below:12pt,sticky:true,text(size:11pt,weight:"regular",[APPENDIX #letter. #upper(it.body)]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  if named{sec("acknowledgements",[Acknowledgements])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1pt,entry-spacing:1pt,hanging-indent:4mm)}else{s("bib_manual")}
  }
}
