#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,lang:"hu",region:"HU",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:1.8pt,spacing:7.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show heading:set block(sticky:true,above:14pt,below:6pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[ábra])
  show figure.where(kind:table):set figure(supplement:[táblázat])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>context{
    block(width:100%,sticky:true,above:6pt,below:6pt,{
      set text(size:11pt)
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      align(center,[
        #if it.numbering!=none{strong([#it.counter.display(it.numbering). #it.supplement]);linebreak()}
        #it.body
      ])
    })
  }
  set table(align:left+top)
  show table:set text(size:11pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)")
  let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
  let app-eq(n)=[(#app-num(n))]
  let target-app(e,n)=[#numbering("A",counter(heading).at(e.location()).first()).#n]
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==figure and e.numbering!=none and e.kind in (image,table){
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let num=if e.numbering==app-num{target-app(e,n)}else{numbering(e.numbering,n)}
      link(it.target,[#num. #e.supplement])
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      link(it.target,if e.numbering==app-eq{[(#target-app(e,n))]}else{numbering(e.numbering,n)})
    }else if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[#numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level)). melléklet])
    }else{it}
  }
  let field(t,b)=if has(b){heading(level:1,numbering:none,t);b}
  let authornote()=if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding")) or au.any(a=>has(a.at("affiliation",default:"")) or has(a.at("email",default:""))) or has(p("occupations"))){
    footnote(numbering:n=>[\*],{
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding");parbreak()}
      for a in au{
        let x=a.at("affiliation",default:"")
        let y=a.at("email",default:"")
        if has(x) or has(y){
          [#a.name #if has(x){[, #x]} #if has(y){[(e-mail: #y)]}.]
          parbreak()
        }
      }
      if has(p("occupations")){p("occupations")}
    })
  }
  {
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:6pt)
    if not meta.is_blind and au.len()>0{align(left,text(size:12pt,au.map(a=>a.name).join(", ")))}
    text(size:16pt,weight:"bold",meta.title)
  }
  if has(s("abstract")){
    parbreak()
    block({
      set par(first-line-indent:0pt,leading:1.8pt)
      strong(s("abstract"))
      authornote()
    })
  }else{authornote()}
  counter(footnote).update(0)
  if has(p("jel")){parbreak();[*Journal of Economic Literature (JEL) kódok:* #p("jel")]}
  if meta.keywords_list.len()>0{parbreak();[*Kulcsszavak:* #meta.keywords_list.join(", ")]}
  if has(p("title_en")) or has(s("abstract-en")) or has(p("keywords_en")){
    parbreak()
    block({
      set text(lang:"en")
      set par(justify:false,first-line-indent:0pt)
      if has(p("title_en")){strong(p("title_en"));parbreak()}
      s("abstract-en")
      if has(p("jel")){parbreak();[*Journal of Economic Literature (JEL) codes:* #p("jel")]}
      if has(p("keywords_en")){parbreak();[*Keywords:* #p("keywords_en")]}
    })
  }
  field("Bevezetés",s("introduction"))
  s("body")
  field("Következtetések",s("conclusion"))
  if not meta.is_blind{field("Összeférhetetlenség",s("conflict-of-interest"))}
  field("Hivatkozások",s("bibliography"))
  if has(s("appendix")){
    heading(level:1,numbering:none,"Mellékletek")
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:app-eq)
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
}
