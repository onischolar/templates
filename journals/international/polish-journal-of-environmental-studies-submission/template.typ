#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let p(k)=meta.at(k,default:"")
  let authors=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+top)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:14pt,below:9pt)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show figure.caption:set align(left)
  set table(align:left+top,stroke:0.5pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(title,body)=if has(body){heading(level:1,numbering:none,title);body}
  let capture(body)={
    show figure: f=>context {
      let q=oni-parts(f)
      if f.kind in (image,table) {
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},n:n,numbering:f.numbering,supplement:f.supplement))<pjoes-deferred>])
      }else{f}
    }
    show table: t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,n:none,numbering:none,supplement:[Table]))<pjoes-deferred>])
    body
  }
  let append-art(kind,title,extra)=context{
    let items=query(<pjoes-deferred>).map(m=>m.value).filter(i=>i.kind==kind)
    if items.len()>0 or has(extra){
      heading(level:1,numbering:none,title)
      for item in items{
        let caption=if item.n!=none{block(width:100%,sticky:item.kind==table,above:6pt,below:6pt,[#item.supplement #numbering(item.numbering,item.n). #if item.title!=none{item.title}])}
        if item.kind==table {caption;item.body}
        else {caption;align(center,item.body)}
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        parbreak()
      }
      extra
    }
  }
  {
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:7pt)
    if has(p("article_type")){p("article_type");parbreak()}
    text(size:22pt,weight:"bold",meta.title)
    parbreak()
    if not meta.is_blind and authors.len()>0{
      let affs=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
      text(size:14pt,weight:"bold",{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          let aff=a.at("affiliation",default:"")
          if has(aff){super(str(affs.position(x=>x==aff)+1))}
          if a.at("corresponding",default:false){super([\*])}
        }
      })
      parbreak()
      for (i,aff) in affs.enumerate(){super(str(i+1));[ #aff];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        if has(a.at("email",default:"")) or has(p("phone")) or has(p("fax")){
          text(size:11pt,[\* Correspondence: #a.name #if has(a.at("email",default:"")){[; e-mail: #a.email]} #if has(p("phone")){[; Tel.: #p("phone")]} #if has(p("fax")){[; Fax: #p("fax")]}])
          parbreak()
        }
      }
    }
    if has(s("abstract")){field("Abstract",s("abstract"))}
    if meta.keywords_list.len()>0{parbreak();text(size:11pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  capture({
    if has(s("introduction")){field("Introduction",s("introduction"))}
    s("body")
    if has(s("conclusion")){field("Conclusions",s("conclusion"))}
  })
  if not meta.is_blind{field("Acknowledgements",s("acknowledgements"))}
  field("Conflict of Interest",s("conflict-of-interest"))
  if has(s("bibliography")){
    field("References and Notes",{
      set par(justify:false,first-line-indent:0pt)
      s("bibliography")
    })
  }
  append-art(table,"List of Tables",s("tables"))
  append-art(image,"List of Figures",s("figures"))
  if has(s("appendix")){
    heading(level:1,numbering:none,"Appendices")
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
}
