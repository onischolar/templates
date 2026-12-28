#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let san=("Arial Narrow",)+latin-sans
  let serif=("Times New Roman",)+latin-serif
  let names=meta.authors.map(a=>a.name)
  set document(title:meta.title,author:if meta.is_blind{()}else{names})
  set page(paper:"a4",margin:(left:20mm,right:15mm,top:20mm,bottom:24.5mm),columns:2,numbering:"1",number-align:right+bottom)
  set columns(gutter:10mm)
  set text(font:serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.1pt,spacing:1.1pt,first-line-indent:(amount:6mm,all:true))
  place(top,scope:"parent",float:true,{
    set text(font:san,size:8pt)
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:3pt)
    align(left,[ISSN 1330-3651 (Print), ISSN 1848-6339 (Online)])
    if has(meta.at("article_type",default:"")){align(right,meta.article_type)}
    v(10pt)
    align(center,text(size:14pt,weight:"bold",meta.title))
    if not meta.is_blind and names.len()>0{v(8pt);align(center,text(size:10pt,names.join(", ")))}
    v(10pt)
    if has(s("abstract")){[ *Abstract:* #s("abstract") ];parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted(key:lower).join("; ")])}
    v(10pt)
  })
  set heading(numbering:"1.1")
  let appendix-eq(n)=[(#numbering("A",counter(heading).get().first()).#n)]
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      let q=if e.numbering==appendix-eq{[(#numbering("A",counter(heading).at(e.location()).first()).#n)]}else{numbering(e.numbering,n)}
      link(it.target,[Eq. #q])
    }else{it}
  }
  show heading:set text(font:san,size:10pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:1.1pt)
  show heading:set block(sticky:true,above:10pt,below:10pt)
  show heading.where(level:1):it=>upper(it)
  show heading.where(level:4):set heading(numbering:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  show figure.caption:set text(font:san,size:8pt)
  show figure.caption:set par(justify:false,leading:1.5pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:3pt,below:3pt)
  show table:set text(size:8pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.5pt)
  set table(align:left+top)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  let section(title,body,numbered:false) = {
    heading(level:1,numbering:if numbered{"1.1"}else{none},title)
    body
  }
  if has(s("introduction")){section("Introduction",s("introduction"),numbered:true)}
  s("body")
  if has(s("conclusion")){section("Conclusion",s("conclusion"),numbered:true)}
  if not meta.is_blind and has(s("acknowledgements")){section("Acknowledgements",s("acknowledgements"))}
  if has(s("bibliography")){
    section("References",{
      set text(size:9pt)
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      s("bibliography")
    })
  }
  if has(s("abbreviations")){section("List of symbols and SI units",s("abbreviations"))}
  if has(s("appendix")){
    section("Appendices",{
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app-num)
      show figure.where(kind:table):set figure(numbering:app-num)
      set math.equation(numbering:appendix-eq)
      show heading.where(level:1,numbering:"A.1"):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    })
  }
  if not meta.is_blind and meta.authors.len()>0{
    section("Contact information",{
      set text(font:san,size:8pt)
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
      let titles=meta.at("contact_titles",default:"").split(";")
      for (i,a) in meta.authors.enumerate(){
        strong(a.name)
        let title=titles.at(i,default:"")
        if has(title){[, #title]}
        if a.at("corresponding",default:false){linebreak();[(Corresponding author)]}
        if has(a.at("affiliation",default:"")){linebreak();a.affiliation}
        if has(a.at("email",default:"")){linebreak();a.email}
        parbreak()
      }
    })
  }
}
