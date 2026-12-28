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
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:main-font,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:42.8mm,bottom:34mm),
    footer-descent:0pt,footer:context align(center,move(dx:-2.5mm,text(size:8pt,counter(page).display("1")))))
  set par(first-line-indent:(amount:12.5mm,all:false),leading:7.9pt,spacing:7.9pt,justify:true)
  let main-title(c)=block(width:100%,below:12pt,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(size:16pt,weight:"bold",c)
  })
  let author-block()={
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    block(width:100%,inset:(left:12.5mm),{
      for a in people{
        let units=a.at("affiliation_list",default:())
        let email=a.at("email",default:"")
        let orcid=a.at("orcid",default:"")
        block(above:5pt,below:6pt,{
          a.name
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
  if article=="review" and not author-doc{
    block(width:100%,below:5pt,{
      set par(first-line-indent:0pt,justify:false)
      text(size:12pt,tr([Reseña de],[Ressenya de],[Review of]))
      if lang!="ca" and has(p("keywords_ca")){text(size:12pt," / Ressenya de")}
      if lang!="en" and meta.keywords_en_list.len()>0{text(size:12pt," / Review of")}
      if lang!="es" and has(p("keywords_es")){text(size:12pt," / Reseña de")}
    })
  }
  main-title(meta.title)
  if article=="review" and not author-doc and has(p("review_identifiers")){
    block(width:100%,below:8pt,{
      set par(first-line-indent:0pt,justify:false)
      text(size:12pt,p("review_identifiers"))
    })
  }
  if author-doc{
    heading(numbering:none,outlined:false,tr([Datos de autoría],[Dades d’autoria],[Author details]))
    author-block()
  }else{
    if named{author-block();v(7pt)}
    let abslabel=tr([Resumen:], [Resum:], [Abstract:])
    let kwlabel=tr([Palabras clave:], [Paraules clau:], [Keywords:])
    let own-key="abstract-"+lang
    let own-abstract=if has(s("abstract")){s("abstract")}else{s(own-key)}
    if has(own-abstract){
      block(width:100%,inset:(left:12.5mm),above:10pt,below:5pt,{
        set par(first-line-indent:0pt,leading:3.5pt,spacing:6pt,justify:true)
        [#strong(abslabel) #own-abstract]
        if meta.keywords_list.len()>0{parbreak();[#strong(kwlabel) #meta.keywords_list.join("; ")]}
      })
    }else if meta.keywords_list.len()>0{
      block(width:100%,inset:(left:12.5mm),{
        set par(first-line-indent:0pt,justify:false)
        [#strong(kwlabel) #meta.keywords_list.join("; ")]
      })
    }
    if has(s("abstract")) and has(s(own-key)) and s("abstract")!=s(own-key) {
      block(width:100%,inset:(left:12.5mm),text(size:9pt,style:"italic",tr([Se han completado dos resúmenes en la misma lengua. Se utiliza el resumen principal; vacíe ese campo para usar el otro.],[S’han emplenat dos resums en la mateixa llengua. S’utilitza el resum principal; buideu aquest camp per a utilitzar l’altre.],[Two same-language abstract fields contain text. The main abstract is used; clear it to use the other version.])))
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
    if lang!="ca"{translated([Català:],p("title_ca"),[Resum:],[Paraules clau:],s("abstract-ca"),p("keywords_ca"),"ca")}
    if lang!="en"{translated([English:],p("title_en"),[Abstract:],[Keywords:],s("abstract-en"),meta.keywords_en_list.join("; "),"en")}
    if lang!="es"{translated([Español:],p("title_es"),[Resumen:],[Palabras clave:],s("abstract-es"),p("keywords_es"),"es")}
    if has(p("study_language")) or has(s("abstract-study")) or has(p("title_study")){
      let study-code=if p("study_lang_code",default:"auto")!="auto"{p("study_lang_code")}else{lang}
      let study-labels=(fr:([Résumé:],[Mots-clés:]),de:([Zusammenfassung:],[Schlüsselwörter:]),pt:([Resumo:],[Palavras-chave:]),it:([Riassunto:],[Parole chiave:]),es:([Resumen:],[Palabras clave:]),ca:([Resum:],[Paraules clau:]),en:([Abstract:],[Keywords:]),zh:([摘要：],[关键词：]),ja:([要旨：],[キーワード：]),ko:([초록:],[주제어:]),ar:([الملخص:],[الكلمات المفتاحية:]),ru:([Аннотация:],[Ключевые слова:])).at(study-code,default:([Abstract:],[Keywords:]))
      translated(if has(p("study_language")){[#p("study_language"):]}else{[]},p("title_study"),study-labels.first(),study-labels.last(),s("abstract-study"),p("keywords_study"),study-code)
    }
    set heading(numbering:if article=="review"{none}else{"1.1.1.1.1"},supplement:tr([Sección],[Secció],[Section]))
    show heading.where(level:1,numbering:"1.1.1.1.1"): h=>context block([#counter(heading).display("1"). #h.body])
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    show heading:set block(above:25.8pt,below:10pt,sticky:true)
    show heading.where(level:2):set text(size:11pt)
    show heading.where(level:2):set block(above:16pt,below:9.5pt,sticky:true)
    show heading.where(level:3):set text(size:11pt,style:"italic")
    show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt,style:"italic")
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
    let unnumbered-parent=false
    for it in body.at("children",default:(body,)){
      if it.func()==heading{
        if it.depth==1{
          unnumbered-parent=(
            [Introducción],[Introducció],[Introduction],[Conclusión],[Conclusiones],
            [Conclusió],[Conclusions],[Conclusion],[Agradecimientos],[Agraïments],
            [Acknowledgments],[Acknowledgements],[Referencias],[Referències],[References]
          ).contains(it.body)
        }
        if unnumbered-parent{
          {set heading(numbering:none);it}
        }else{it}
      }else{it}
    }
    if article=="review" and named and has(s("acknowledgements")){
      {show heading:set text(size:11pt);heading(numbering:none,tr([Agradecimientos],[Agraïments],[Acknowledgments]))}
      s("acknowledgements")
    }
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[Referències],[References]))
      set par(first-line-indent:0pt,leading:1.7pt,spacing:1.7pt,justify:false)
      render-bib(s("bibliography"),size:11pt,leading:1.7pt,entry-spacing:6pt,hanging-indent:12.5mm)
    }
    if has(s("appendix")){
      heading(numbering:none,tr([Anexos],[Annexos],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Anexo],[Annex],[Appendix]))
      s("appendix")
    }
  }
}
