#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let aff=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let line-numbers=meta.at("line_numbers",default:"yes")=="yes"
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:176mm,height:250mm,margin:20mm)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.65pt,spacing:1.65pt,first-line-indent:(amount:8mm,all:true))
  set par.line(numbering:"1",numbering-scope:"document") if line-numbers
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:12pt,below:10pt,sticky:true,width:100%)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set block(inset:(left:8mm),above:8pt,below:3pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:1.5pt)
  set table(stroke:(x:none,y:.5pt))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:true,leading:1.5pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,above:4pt,below:4pt,sticky:true)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show ref:r=>{
    let e=r.element
    if e!=none and e.func()==figure and e.kind==image{
      let no=numbering(e.numbering,..e.counter.at(e.location()))
      link(r.target,[Fig. #no])
    }else{r}
  }
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  let sec(t,k)=if has(s(k)){heading(t);s(k)}
  align(right,text(style:"italic")[Agronomy Research])
  block(width:100%,above:25pt,below:12pt,align(center,text(size:14pt,weight:"bold",meta.title)))
  if au.len()>0{
    block(width:100%,below:10pt,align(center,{
      set par(first-line-indent:0pt,justify:false)
      au.map(a=>{
        let v=a.at("affiliation",default:"")
        [#a.name#if has(v){super(str(aff.position(x=>x==v)+1))}#if a.at("corresponding",default:false){super([\*])}]
      }).join([, ],last:[ and ])
    }))
    block(width:100%,below:16pt,{
      set par(first-line-indent:0pt)
      for (i,a) in aff.enumerate(){[#super(str(i+1))#a];parbreak()}
      for a in au.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))){
        [#super([\*]) Correspondence: #a.email]
        parbreak()
      }
    })
  }
  if has(s("abstract")){
    block(width:100%,below:10pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt)
      [*Abstract.* #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:10pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt)
      [*Key words:* #meta.keywords_list.sorted(key:lower).join(", ").]
    })
  }
  sec([Introduction],"introduction")
  s("body")
  sec([Conclusions],"conclusion")
  if named and has(s("acknowledgements")){
    block(width:100%,above:10pt,below:6pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt)
      [*ACKNOWLEDGEMENTS.* #s("acknowledgements")]
    })
  }
  if named and has(s("funding")){[*Funding.* #s("funding")];parbreak()}
  if has(s("ai-declaration")){
    block(width:100%,above:8pt,below:10pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt)
      [*DECLARATION OF AI USE.* #s("ai-declaration")]
    })
  }
  if has(s("bibliography")){
    heading([References])
    {
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:8mm)
    }
  }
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
}
