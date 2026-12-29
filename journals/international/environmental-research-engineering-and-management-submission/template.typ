#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let ln=meta.at("line_numbers",default:"yes")=="yes"
  let short(t)=if t.len()>72{
    let words=t.split(" ")
    let choices=range(1,words.len()+1).filter(i=>words.slice(0,i).join(" ").len()<=69)
    if choices.len()>0{words.slice(0,choices.last()).join(" ")+"…"}else{t.slice(0,69)+"…"}
  }else{t}
  let run=meta.at("running_title",default:"")
  if not has(run){run=short(meta.title)}
  let auhead=if au.len()>0{short(au.map(a=>{
    let parts=a.name.split(" ")
    if parts.len()>1{parts.slice(0,-1).filter(x=>x.len()>0).map(x=>x.at(0)+".").join(" ")+" "+parts.last()}else{a.name}
  }).join(", "))}else{""}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:20mm,bottom:20mm),numbering:"1",number-align:bottom+center,
    header:context align(right,text(size:10pt,if calc.odd(counter(page).get().first()){run}else{auhead})))
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.5pt,spacing:1.5pt,first-line-indent:(amount:7.5mm,all:true))
  set par.line(numbering:"1",numbering-scope:"page") if ln
  set heading(numbering:(..ns)=>if ns.pos().len()<=3{numbering("1.1",..ns.pos())})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:20pt,below:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:f=>h(0.25em)+[(#f.body)]
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt,style:"italic")
  show figure.caption:set par(justify:false,leading:1.35pt,first-line-indent:0pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,above:10pt,below:10pt,align(if c.kind==table{left}else{center},c))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:1.35pt)
  set table(align:left+top,stroke:.75pt)
  set math.equation(numbering:"(1)")
  show math.equation:set text(size:10pt)
  block(width:100%,above:10pt,below:16pt,{
    set par(justify:false,first-line-indent:0pt,leading:2.4pt)
    text(size:16pt,weight:"bold",meta.title)
  })
  if au.len()>0{
    let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    block(width:100%,below:10pt,{
      set par(justify:false,first-line-indent:0pt,leading:2.1pt)
      text(size:14pt,weight:"bold",au.map(a=>{
        let f=a.at("affiliation",default:"")
        [#a.name#if has(f){super(str(aff.position(x=>x==f)+1))}#if a.at("corresponding",default:false){super([\*])}]
      }).join(", "))
    })
    {
      set par(justify:false,first-line-indent:0pt)
      set text(style:"italic")
      for (i,f) in aff.enumerate(){[#super(str(i+1)) #f];parbreak()}
      for a in au{
        if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){[\*]}else{[#a.name: ]}#a.email];parbreak()}
      }
    }
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,above:20pt,below:20pt,inset:(left:10mm,right:10mm),{
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();text(style:"italic",[*Keywords:* #meta.keywords_list.join(", ")])}
    })
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
    s("funding")
  }
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:0pt)
  }
  if named and has(s("author-information")){
    heading(numbering:none,[Author information])
    block(width:100%,stroke:.5pt,inset:5pt,s("author-information"))
  }
}
