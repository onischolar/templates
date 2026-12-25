#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let lang=meta.lang_code
  let tr(es,ca,en)=if lang=="ca"{ca}else if lang=="es"{es}else{en}
  let main-font=("Perpetua",)+latin-serif
  let article=p("article_type",default:"research")
  let author-doc=p("output_type",default:"manuscript")=="author-details"
  let named=not meta.is_blind and (author-doc or article=="review")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:main-font,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(x:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:center+bottom)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:7.7pt,spacing:7.7pt,justify:true)
  let main-title(c)=block(width:100%,below:12pt,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(size:16pt,weight:"bold",c)
  })
  let author-block()={
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    block(width:100%,inset:(left:12.5mm),{
      for a in people{
        let units=a.at("affiliation_list",default:())
        let email=a.at("email",default:"")
        let orcid=a.at("orcid",default:"")
        block(above:5pt,below:6pt,{
          strong(a.name)
          if a.name==p("corresponding_author"){
            [ (#tr("Autor para correspondencia","Autor de correspondència","Corresponding author"))]
          }
          for u in units{
            if has(u.name){linebreak();u.name}
          }
          if has(email){linebreak();link("mailto:"+email,email)}
          if has(orcid){linebreak();orcid}
        })
      }
      if has(s("author-note")){block(s("author-note"))}
      if has(s("funding")){block(s("funding"))}
      if author-doc and has(s("acknowledgements")){block(s("acknowledgements"))}
    })
  }
  main-title(meta.title)
  if author-doc{
    heading(numbering:none,outlined:false,tr([Datos de autoría],[Dades d’autoria],[Author details]))
    author-block()
  }else{
    if named{author-block();v(7pt)}
    let abslabel=tr([Resumen:], [Resum:], [Abstract:])
    let kwlabel=tr([Palabras clave:], [Paraules clau:], [Keywords:])
    if has(s("abstract")){
      block(width:100%,above:10pt,below:5pt,{
        set par(first-line-indent:(amount:12.5mm,all:true),leading:5pt,spacing:5pt,justify:true)
        [#strong(abslabel) #s("abstract")]
        if meta.keywords_list.len()>0{parbreak();[#strong(kwlabel) #meta.keywords_list.join("; ")]}
      })
    }else if meta.keywords_list.len()>0{
      block([#strong(kwlabel) #meta.keywords_list.join("; ")])
    }
    let translated(key,ttl,a,klabel,content,keys,code)={
      if has(ttl) or has(content) or has(keys){
        block(width:100%,inset:(left:12.5mm),above:10pt,below:5pt,{
          set text(size:9pt,style:"italic",lang:code)
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
          if has(key) or has(ttl){
            block(sticky:has(content),above:0pt,below:0pt,{
              if has(key){strong(key);if has(ttl){linebreak()}}
              if has(ttl){strong(ttl)}
            })
          }
          if has(content){[#strong(a) #content]}
          if has(keys){parbreak();[#strong(klabel) #keys]}
        })
      }
    }
    if lang!="es"{translated([Español:],p("title_es"),[Resumen:],[Palabras clave:],s("abstract-es"),p("keywords_es"),"es")}
    if lang!="ca"{translated([Català:],p("title_ca"),[Resum:],[Paraules clau:],s("abstract-ca"),p("keywords_ca"),"ca")}
    if lang!="en"{translated([English:],p("title_en"),[Abstract:],[Keywords:],s("abstract-en"),meta.keywords_en_list.join("; "),"en")}
    if has(p("study_language")) or has(s("abstract-study")) or has(p("title_study")){
      let study-code=if p("study_lang_code",default:"auto")!="auto"{p("study_lang_code")}else{lang}
      let study-labels=(fr:([Résumé:],[Mots-clés:]),de:([Zusammenfassung:],[Schlüsselwörter:]),pt:([Resumo:],[Palavras-chave:]),it:([Riassunto:],[Parole chiave:]),es:([Resumen:],[Palabras clave:]),ca:([Resum:],[Paraules clau:]),en:([Abstract:],[Keywords:]),zh:([摘要：],[关键词：]),ja:([要旨：],[キーワード：]),ko:([초록:],[주제어:]),ar:([الملخص:],[الكلمات المفتاحية:]),ru:([Аннотация:],[Ключевые слова:])).at(study-code,default:([Abstract:],[Keywords:]))
      translated(if has(p("study_language")){[#p("study_language"):]}else{[]},p("title_study"),study-labels.first(),study-labels.last(),s("abstract-study"),p("keywords_study"),study-code)
    }
    set heading(numbering:"1.1.1.1.1",supplement:tr([Sección],[Secció],[Section]))
    show heading.where(level:1,numbering:"1.1.1.1.1"): h=>context block([#counter(heading).display("1"). #h.body])
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    show heading:set block(above:12pt,below:9pt,sticky:true)
    show heading.where(level:2):set text(size:11pt)
    show heading.where(level:3):set text(size:11pt,style:"italic")
    show heading.where(level:4):set text(size:10pt,style:"italic")
    show figure.where(kind:image):set figure(supplement:tr([Figura],[Figura],[Figure]),numbering:"1")
    show figure.where(kind:table):set figure(supplement:tr([Tabla],[Taula],[Table]),numbering:"1")
    // The original journal places both kinds of caption above their objects.
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure(gap:5pt)
    show figure.caption:c=>context block(width:100%,sticky:c.position==top,below:7pt,{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      align(center,{
        if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()}
        emph(c.body)
      })
    })
    show figure:set block(above:7.7pt,below:7.7pt)
    set table(align:left+top)
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    set math.equation(numbering:"(1)",supplement:tr([Ecuación],[Equació],[Equation]))
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let body=s("body")
    for it in body.at("children",default:(body,)){
      if it.func()==heading and it.depth==1 and ([Introducción],[Introducció],[Introduction]).contains(it.body){
        {set heading(numbering:none);it}
      }else{it}
    }
    if article=="review" and named and has(s("acknowledgements")){
      heading(numbering:none,tr([Agradecimientos],[Agraïments],[Acknowledgments]))
      s("acknowledgements")
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[Referències],[References]))
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:4pt,hanging-indent:12.5mm)
    }
    if has(s("appendix")){
      heading(numbering:none,tr([Anexos],[Annexos],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anexo],[Annex],[Appendix]))
      s("appendix")
    }
  }
}
