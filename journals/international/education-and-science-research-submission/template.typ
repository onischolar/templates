#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let tr=g("lang",d:"tr").starts-with("tr")
  let l(t,e)=if tr{t}else{e}
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("export_part",d:"full")
  let font=("Palatino Linotype",)+latin-serif
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:font,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:20.4pt,spacing:20.4pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt,top-edge:12pt)
  show heading:set block(width:100%,sticky:true,above:32.4pt,below:20.4pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure:set block(above:20.4pt,below:20.4pt)
  set figure.caption(position:top)
  set figure(numbering:"1")
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:5pt)
  show table.cell:set par(leading:20.4pt,spacing:20.4pt)
  show footnote.entry:set text(font:font,size:12pt,top-edge:12pt)
  show footnote.entry:set par(leading:20.4pt,spacing:20.4pt)
  let title1=meta.title
  let title2=g("translated_title")
  let keys=g("keywords_list",d:())
  let altkeys=g("translated_keywords")
  let affiliation(x)=x.at("affiliation_list",default:()).map(u=>u.name).join("; ")
  let units=a.map(affiliation).filter(has).dedup()
  let marks=g("author_marks").split(";").map(str.trim)
  let authorline()=a.enumerate().map(((i,x))=>{
    x.name
    let u=affiliation(x)
    let id=if has(u){str(units.position(v=>v==u)+1)}else{""}
    let mark=marks.at(i,default:"")
    let sig=(id,mark,if g("corresponding_author")==x.name{"*"}else{""}).filter(has).join(",")
    if has(sig){super(sig)}
  }).join(", ")
  let titlepage()={
    set text(font:("Arial",)+latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt)
    set par(leading:3.65pt,spacing:5pt,first-line-indent:0pt)
    align(center,text(font:("Roboto Slab",)+latin-serif,size:12pt,top-edge:12pt,weight:"bold")[Education and Science Title Page / Eğitim ve Bilim Kapak Sayfası])
    let rows=(
      ([Manuscript Title],if tr{title2}else{title1}),
      ([Aday Makale Başlık],if tr{title1}else{title2}),
      ([Authors / Yazarlar],authorline()),
      ([Affiliation / Kurumlar],units.enumerate().map(((i,u))=>[#(i+1). #u]).join(parbreak())),
      ([ORCiD],a.enumerate().map(((i,x))=>if has(x.at("orcid",default:"")){[#(i+1). #x.orcid]}).join(parbreak())),
      ([Email / E-posta],a.enumerate().map(((i,x))=>if has(x.at("email",default:"")){[#(i+1). #x.email]}).join(parbreak())),
      ([Contact information / Sorumlu yazar iletişim bilgileri],(g("corresponding_author"),a.filter(x=>x.name==g("corresponding_author")).map(x=>x.at("email",default:"")).filter(has).join(", "),g("correspondence_address"),g("correspondence_phone")).filter(has).join(", ")),
      ([Equal contribution / Eşit katkı],g("equal_contributions")),
      ([Word count / Sözcük sayısı],g("word_count")),
      ([Number of figures / Şekil sayısı],g("figure_count")),
      ([Number of tables / Tablo sayısı],g("table_count")),
      ([Author contribution / Yazar katkısı],s("author-contributions")),
      ([Ethics committee approval / Etik kurul onayı],s("ethics")),
      ([Conflicts of interest / Çıkar çatışması],s("competing-interests")),
      ([Funding / Finansman],s("funding")),
      ([Previous presentation / Önceki sunum],s("previous-presentation")),
      ([Acknowledgments / Teşekkürler],s("acknowledgements")),
      ([Generative AI declaration / Yapay zeka kullanım beyanı],s("ai-disclosure")),
    )
    for (label,val) in rows{
      block(width:100%,stroke:.5pt,inset:6pt,above:0pt,below:0pt,{
        block(sticky:true,strong(label))
        if has(val){val}
      })
    }
  }
  let abs(title,contents,k,other:false)={
    if has(contents) or has(k){
      if has(title){align(center,strong(title));parbreak()}
      if has(contents){block(sticky:true,strong(if other{l([Abstract],[Öz])}else{l([Öz],[Abstract])}));contents;parbreak()}
      if has(k){strong(if other{l([Keywords:],[Anahtar Kelimeler:])}else{l([Anahtar Kelimeler:],[Keywords:])});[ #k]}
      parbreak()
    }
  }
  let supplements()=if has(s("supplementary-material")){
    heading(l([Ek elektronik materyal],[Electronic supplementary material]))
    s("supplementary-material")
  }
  if mode=="title-page"{if named{titlepage()}else{align(center,strong(title1))}}
  else if mode=="supplement"{supplements()}
  else{
    if mode=="full" and named and (a.len()>0 or has(title2) or ("author-contributions","ethics","competing-interests","funding","previous-presentation","acknowledgements","ai-disclosure").any(k=>has(s(k)))){titlepage();pagebreak(weak:true)}
    align(center,strong(title1))
    if named and mode=="main" and a.len()>0{
      align(center,authorline())
      for x in a{if has(affiliation(x)){align(center,affiliation(x))}}
    }
    abs(none,s("abstract"),keys.join(", "))
    let trans=s(if tr{"abstract-en"}else{"abstract-tr"})
    let same=s(if tr{"abstract-tr"}else{"abstract-en"})
    if has(same){same;parbreak()}
    if has(trans) or has(altkeys) or has(title2){
      abs(title2,trans,altkeys,other:true)
    }
    if has(s("body")){
      {
        show heading.where(level:1):h=>{
          pagebreak(weak:true)
          h
        }
        s("body")
      }
    }
    s("figures")
    s("tables")
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(l([Kaynakça],[References]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:20.4pt,entry-spacing:20.4pt,hanging-indent:12.7mm)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:l([Ek],[Appendix]))
      show heading.where(level:1):h=>block(width:100%,sticky:true,context [#l([Ek],[Appendix]) #counter(heading).display(h.numbering) – #h.body])
      set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n))
      set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
      let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      for el in s("appendix").at("children",default:(s("appendix"),)){
        if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
        el
      }
    }
    if mode=="full"{supplements()}
    else if has(s("supplementary-material")){parbreak();emph(l([Ek elektronik materyali görmek için ek materyal dışa aktarımını seçin.],[Choose Supplementary material export to view the electronic supplementary material.]))}
    if named and mode=="main" and ("author-contributions","ethics","competing-interests","funding","previous-presentation","acknowledgements","ai-disclosure").any(k=>has(s(k))){
      parbreak()
      emph(l([Beyanlar ve teşekkürler kapak sayfasında yer alır.],[Declarations and acknowledgments appear in the Title page export.]))
    }
  }
}
