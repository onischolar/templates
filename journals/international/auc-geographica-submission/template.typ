#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let titlepage=meta.at("export_part",default:"manuscript")=="title-page"
  let ln=meta.at("line_numbers",default:"yes")=="yes" and not titlepage
  let lead=if meta.at("line_spacing",default:"double")=="1.5"{8.7pt}else{15.6pt}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:lead,spacing:lead,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if ln
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",..ns.pos())}else if ns.pos().len()<=3{numbering("1.1",..ns.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false)
  show heading:set block(width:100%,sticky:true,above:lead+12pt,below:lead)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  // Author instructions disallow page footnotes; retain their content inline.
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:f=>h(0.25em)+[(#f.body)]
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[ ])
  show table:set par(first-line-indent:0pt,leading:lead)
  set table(align:left+top,stroke:.5pt)
  show table.cell.where(y:0):set text(weight:"regular")
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show: oni-figures.with(layout:p=>{
    let cap=block(width:100%,sticky:p.kind==table,above:6pt,below:6pt,{
      set par(justify:false,first-line-indent:0pt,leading:lead)
      align(left,[#if p.number!=none{strong(p.number)} #p.title])
      if p.translated!=none{parbreak();align(left,p.translated)}
    })
    if p.kind==table{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  block(width:100%,below:lead+12pt,{
    set par(justify:false)
    strong(meta.title)
  })
  if au.len()>0{
    let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    block(width:100%,below:lead,{
      au.map(a=>{
        let f=a.at("affiliation",default:"")
        [#a.name#if has(f){super(str(aff.position(x=>x==f)+1))}#if a.at("corresponding",default:false){super([\*])}]
      }).join([, ])
    })
    for (i,f) in aff.enumerate(){[#super(str(i+1)) #f];parbreak()}
    for a in au{
      if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){[\*Corresponding author: ]}else{[#a.name: ]}#a.email];parbreak()}
    }
  }
  if not titlepage{
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
    if meta.keywords_list.len()>0{
      parbreak()
      [Keywords: #meta.keywords_list.join("; ")]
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
      heading(numbering:none,[Acknowledgments])
      s("acknowledgements")
      s("funding")
    }
    if has(s("bibliography")){
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
    }
  }
}
