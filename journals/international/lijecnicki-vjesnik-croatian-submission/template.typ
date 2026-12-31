#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  show: if mode=="complete"{oni-figures.with(translated:(image:[Figure],table:[Table]))}else{body=>body}
  let authors=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"hr",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:14.3pt,spacing:20.3pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:5pt)
  show heading:set block(sticky:true,above:20pt,below:12pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Slika])
  show figure.where(kind:table):set figure(supplement:[Tablica])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(leading:3pt,first-line-indent:0pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Dodatak #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body)=if has(body){heading(level:1,numbering:none,title);body}
  let abbreviations=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let titlepage()={
    set par(justify:false,first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
    if has(p("article_type")){p("article_type");parbreak()}
    strong(meta.title)
    if has(p("title_en")){parbreak();text(lang:"en",weight:"bold",p("title_en"))}
    if not meta.is_blind and authors.len()>0{
      parbreak()
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let aff=a.at("affiliation",default:"")
        if has(aff){super(str(abbreviations.position(x=>x==aff)+1))}
      }
      parbreak()
      for (i,aff) in abbreviations.enumerate(){[#super(str(i+1)) #aff];parbreak()}
      if has(p("workplace")){[Ustanova u kojoj je rad napravljen: #p("workplace")];parbreak()}
      let deg=p("author_degrees").split(";")
      for (i,a) in authors.enumerate(){
        if has(deg.at(i,default:"")){[#a.name, #deg.at(i)];if has(a.at("affiliation",default:"")){[, #a.affiliation]};parbreak()}
      }
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        [Dopisni autor: #a.name]
        if has(p("correspondence")){parbreak();p("correspondence")}
        if has(a.at("email",default:"")){parbreak();[E-pošta: #a.email]}
        parbreak()
      }
    }
    if has(p("running_title")){v(1fr);[Skraćeni naslov: #p("running_title")]}
  }
  let abstractblock()={
    if ("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){
      heading(level:1,numbering:none,"Sažetak")
      s("abstract")
      for (k,label) in (("abstract-background","Cilj"),("abstract-methods","Materijali i metode"),("abstract-results","Rezultati"),("abstract-conclusion","Zaključci")){
        if has(s(k)){parbreak();[*#label:* #s(k)]}
      }
    }
    if meta.keywords_list.len()>0{parbreak();[*Ključne riječi:* #meta.keywords_list.join("; ")]}
    if has(s("abstract-en")) or has(p("keywords_en")){
      set text(lang:"en")
      if has(s("abstract-en")){field("Summary",s("abstract-en"))}
      if has(p("keywords_en")){parbreak();[*Keywords:* #p("keywords_en")]}
    }
  }
  let appendices()=if has(s("appendix")){
    heading(level:1,numbering:none,"Dodatci")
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
  let capture(body)={
    show figure:f=>context{
      let q=oni-parts(f)
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      let label=if f.numbering==none{none}else{numbering(f.numbering,n)}
      if f.kind==table{
        pdf.artifact([#metadata((body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:label))<lv-table>])
        block(width:100%,above:6pt,below:6pt,[Tablica #label — na kraju rukopisa.])
      }else if f.kind==image{
        if mode=="complete"{f}
        else{
          pdf.artifact([#metadata(label)<lv-image>])
          if q==none{if f.caption!=none{f.caption}}
          else{
            block(width:100%,above:6pt,below:6pt,[Slika #label. #if q.title!=none{q.title}])
            if q.translated!=none{block(width:100%,[Figure #label. #q.translated])}
            if q.note!=none{block(q.note)}
          }
          block(width:100%,[Slika se predaje kao zasebna datoteka.])
        }
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((body:t,title:none,translated:none,note:none,label:none))<lv-table>#block(above:6pt,below:6pt)[Tablica bez broja — na kraju rukopisa.]])
    body
  }
  titlepage()
  if mode!="title-page"{
    if ("abstract","abstract-en","abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))) or meta.keywords_list.len()>0{
      pagebreak(weak:true)
      abstractblock()
    }
    if ("introduction","body","conclusion","appendix","tables","figures","bibliography").any(k=>has(s(k))){pagebreak(weak:true)}
    capture({
      show heading.where(level:1,numbering:none):it=>{pagebreak(weak:true);it}
      field("Uvod",s("introduction"))
      s("body")
      field("Zaključci",s("conclusion"))
      field("Primjena umjetne inteligencije",s("ai-disclosure"))
      appendices()
      s("tables")
      s("figures")
    })
    if has(s("conflict-of-interest")) or has(s("funding")) or (not meta.is_blind and has(s("author-contributions"))){
      pagebreak(weak:true)
      heading(level:1,numbering:none,"Mogući sukob interesa")
      if has(s("funding")){[*Financiranje:* #s("funding")];parbreak()}
      if not meta.is_blind and has(s("author-contributions")){[*Doprinos autora:* #s("author-contributions")];parbreak()}
      s("conflict-of-interest")
    }
    if not meta.is_blind{field("Zahvale",s("acknowledgements"))}
    if not meta.is_blind and has(p("orcid")){parbreak();[ORCID: #p("orcid")];parbreak()}
    if has(s("bibliography")){
      pagebreak(weak:true)
      field("Literatura",{set par(justify:false,first-line-indent:0pt);s("bibliography")})
    }
    context for a in query(<lv-table>).map(m=>m.value){
      pagebreak(weak:true)
      let cap=if a.label!=none{[Tablica #a.label. #if a.title!=none{a.title} #if a.translated!=none{linebreak();[Table #a.label. #a.translated]}]}
      if cap!=none{
        show figure.where(kind:table):set block(breakable:true)
        figure(a.body,kind:table,caption:cap,numbering:none,outlined:false,supplement:[])
      }else{
        show figure.where(kind:table):set block(breakable:measure(a.body,width:160mm).height>230mm)
        figure(a.body,kind:table,caption:none,numbering:none,outlined:false)
      }
      if a.note!=none{block(a.note)}
    }
  }
}
