#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let author=if names.len()>0{names.join(", ")}else{[]}
  let kind=if m("degree_type")=="dissertation"{[Dissertation]}else{[Thesis]}
  let size=if m("body_size")=="12"{12pt}else{11pt}
  let baseline=size*if m("line_spacing")=="2"{2.3}else{1.72}
  let lead=baseline - size
  let chapter-based=m("counter_style")=="chapter"
  let chapter-word=if m("chapter_label")=="section"{[Section]}else{[Chapter]}
  let date=if has(m("year")){[#m("month") #m("year")]}else{[]}
  let work=("abstract","vita","acknowledgements","dedication","abbreviations","ai-disclosure","contribution","preface","body","bibliography","appendix").any(k=>has(s(k))) or has(m("ai_statement"))
  let next()=pagebreak(weak:true)
  let front-title(t,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,t))
  let numbering-head(n)=context align(right,move(dy:-3pt,counter(page).display(n)))
  show: oni-academic-defaults.with(continued:(none,[continued #v(4pt)],[continued #v(4pt)]),repeat-caption:true)
  show: oni-figures
  show link:it=>if type(it.dest)==str{it.body}else{it}
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:(left:1.25in,right:1in,top:1in,bottom:1in),numbering:none)
  set text(font:latin-serif,size:size,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:0.5in,all:true),justify:false)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:baseline,below:lead,sticky:true)
  align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has(meta.title){text(size:16pt,weight:"bold",meta.title)}
    v(3*baseline)
    par([A #kind])
    par([Presented in Partial Fulfillment of the Requirements for the])
    if has(m("degree")){par([Degree of #m("degree")])}
    if has(m("major")){
      par([with a])
      par([Major in #m("major")])
    }
    par([in the])
    par([College of Graduate Studies])
    par([University of Idaho])
    if names.len()>0{
      par([by])
      par(author)
    }
    if named and (has(m("advisor")) or has(m("committee")) or has(m("administrator"))){
      v(2*baseline)
      par([Approved by:])
      if has(m("advisor")){par([Major Professor: #m("advisor")])}
      if has(m("committee")){par([Committee Members: #m("committee")])}
      if has(m("administrator")){par([Department Administrator: #m("administrator")])}
    }
    if has(date){
      v(1fr)
      par(date)
      v(0.35in)
    }
  })
  if work{
    next()
    set page(numbering:"i",number-align:top+right,header:numbering-head("i"),header-ascent:0.25in,footer:none)
    counter(page).update(2)
    if has(s("abstract")){
      front-title([Abstract])
      s("abstract")
      next()
    }
    if named and has(s("vita")){
      front-title([Vita])
      s("vita")
      next()
    }
    if named and has(s("acknowledgements")){
      front-title([Acknowledgments])
      s("acknowledgements")
      next()
    }
    if named and has(s("dedication")){
      align(center+horizon,{
        set par(first-line-indent:0pt)
        front-title([Dedication])
        s("dedication")
      })
      next()
    }
    context if query(heading.where(outlined:true)).len()>0{
      front-title([Table of Contents],outlined:false)
      set par(first-line-indent:0pt,leading:lead,spacing:lead+5pt)
      outline(title:none,depth:3,indent:0.2in)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{
      front-title([List of Tables])
      set par(first-line-indent:0pt,leading:lead,spacing:lead+5pt)
      outline(title:none,target:figure.where(kind:table,outlined:true))
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{
      front-title([List of Figures])
      set par(first-line-indent:0pt,leading:lead,spacing:lead+5pt)
      outline(title:none,target:figure.where(kind:image,outlined:true))
      next()
    }
    if has(s("abbreviations")){
      front-title([List of Abbreviations])
      set par(first-line-indent:0pt)
      s("abbreviations")
      next()
    }
    if named and (has(s("ai-disclosure")) or has(m("ai_statement"))){
      front-title([Statement on the Use of Artificial Intelligence])
      if has(s("ai-disclosure")){s("ai-disclosure")}else{m("ai_statement")}
      next()
    }
    if named and has(s("contribution")){
      front-title([Statement of Contribution])
      s("contribution")
      next()
    }
    if has(s("preface")){
      front-title([Preface])
      s("preface")
      next()
    }
    set page(numbering:"1",number-align:top+right,header:numbering-head("1"),header-ascent:0.25in,footer:none)
    counter(page).update(1)
    next()
    counter(heading).update(0)
    let reset-figures()={
      if chapter-based{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
    }
    set heading(numbering:none,supplement:none)
    show heading.where(level:1):set heading(numbering:n=>[#chapter-word #n:],supplement:none)
    show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set heading(numbering:none)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:3):set text(size:size,weight:"bold")
    show heading.where(level:4):set text(size:size,weight:"regular",style:"italic")
    show heading.where(level:5):set text(size:size,weight:"regular")
    show heading.where(level:6):set text(size:size,weight:"regular")
    set figure(numbering:if chapter-based{n=>[#counter(heading).get().first().#n]}else{"1"},gap:6pt)
    set math.equation(numbering:if chapter-based{n=>[(#counter(heading).get().first().#n)]}else{"(1)"})
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if has(s("body")){
      show heading.where(level:1):h=>{
        next()
        reset-figures()
        h
      }
      s("body")
    }
    if has(s("bibliography")){
      next()
      front-title(m("refs_title"))
      render-bib(s("bibliography"),size:size,leading:0pt,entry-spacing:size,hanging-indent:0.5in)
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:none)
      set figure(numbering:if chapter-based{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
      set math.equation(numbering:if chapter-based{n=>[(#numbering("A",counter(heading).get().first()).#n)]}else{"(1)"})
      show heading.where(level:1):h=>{
        next()
        reset-figures()
        h
      }
      s("appendix")
    }
  }
}
