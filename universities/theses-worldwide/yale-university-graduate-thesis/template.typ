#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let locale=get("lang",default:"en-US")
  let lang=locale.split("-").first()
  let local=if locale=="zh-TW"{"zh-tw"}else{lang}
  let terms=(
    en:("Chapter","Appendix","Table","Continued","Abstract","Table of Contents","Acknowledgments","Dedication","Preface","List of Tables","List of Figures","List of Abbreviations","List of Symbols","Bibliography","Introduction","Conclusion"),
    es:("Capítulo","Apéndice","Tabla","continuación","Resumen","Índice","Agradecimientos","Dedicatoria","Prefacio","Lista de tablas","Lista de figuras","Lista de abreviaturas","Lista de símbolos","Bibliografía","Introducción","Conclusión"),
    fr:("Chapitre","Annexe","Tableau","suite","Résumé","Table des matières","Remerciements","Dédicace","Préface","Liste des tableaux","Liste des figures","Liste des abréviations","Liste des symboles","Bibliographie","Introduction","Conclusion"),
    de:("Kapitel","Anhang","Tabelle","Fortsetzung","Zusammenfassung","Inhaltsverzeichnis","Danksagung","Widmung","Vorwort","Tabellenverzeichnis","Abbildungsverzeichnis","Abkürzungsverzeichnis","Symbolverzeichnis","Literaturverzeichnis","Einleitung","Fazit"),
    pt:("Capítulo","Apêndice","Tabela","Continuação","Resumo","Sumário","Agradecimentos","Dedicatória","Prefácio","Lista de tabelas","Lista de figuras","Lista de abreviaturas","Lista de símbolos","Referências","Introdução","Conclusão"),
    it:("Capitolo","Appendice","Tabella","continua","Riassunto","Indice","Ringraziamenti","Dedica","Prefazione","Elenco delle tabelle","Elenco delle figure","Elenco delle abbreviazioni","Elenco dei simboli","Bibliografia","Introduzione","Conclusione"),
    ru:("Глава","Приложение","Таблица","продолжение","Аннотация","Содержание","Благодарности","Посвящение","Предисловие","Список таблиц","Список рисунков","Список сокращений","Список обозначений","Библиография","Введение","Заключение"),
    tr:("Bölüm","Ek","Tablo","Devamı","Özet","İçindekiler","Teşekkür","İthaf","Önsöz","Tablolar Listesi","Şekiller Listesi","Kısaltmalar Listesi","Simgeler Listesi","Kaynakça","Giriş","Sonuç"),
    vi:("Chương","Phụ lục","Bảng","tiếp theo","Tóm tắt","Mục lục","Lời cảm ơn","Lời đề tặng","Lời nói đầu","Danh mục bảng","Danh mục hình","Danh mục chữ viết tắt","Danh mục ký hiệu","Tài liệu tham khảo","Mở đầu","Kết luận"),
    ja:("章","付録","表","続き","要旨","目次","謝辞","献辞","序文","表目次","図目次","略語一覧","記号一覧","参考文献","序論","結論"),
    ko:("장","부록","표","계속","초록","목차","감사의 글","헌사","서문","표 목차","그림 목차","약어 목록","기호 목록","참고문헌","서론","결론"),
    zh:("章","附录","表","续","摘要","目录","致谢","献词","前言","表目录","图目录","缩略语表","符号表","参考文献","绪论","结论"),
    "zh-tw":("章","附錄","表","續","摘要","目錄","致謝","獻詞","前言","表目錄","圖目錄","縮略語表","符號表","參考文獻","緒論","結論"),
  )
  let terms=terms.at(local,default:terms.en)
  let (chapter-word,appendix-word,table-word,continued-word,abstract-word,toc-word,ack-word,dedication-word,preface-word,lot-word,lof-word,abbr-word,symbol-word,bib-word,intro-word,conclusion-word)=terms
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,[#table-word #counter(figure.where(kind:table)).display() (#continued-word)]))
  })
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let adviser=if named{get("adviser")}else{""}
  let chair=if named{get("committee_chair")}else{""}
  let month=get("conferral_month",default:"May")
  let year=get("conferral_year")
  let cy=if month=="December" and year.match(regex("^\\d{4}$"))!=none{str(int(year)+1)}else{year}
  let alt-title=get("title_other")
  let bib=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","abstract-other","lay-summary","acknowledgements","dedication","preface","abbreviations","symbols","introduction","body","conclusion","appendix").any(present) or bib
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let size=int(get("font_size",default:"12"))*1pt
  let single=0.22*size
  let line=size+single
  let baseline=2*line
  let leading=baseline - size
  let font=if get("font",default:"sans")=="serif"{latin-serif}else{latin-sans}
  let chapter-fig=get("figure_numbering",default:"continuous")=="chapter"
  let folio(fmt)=context align(right,move(dx:36pt,counter(page).display(fmt)))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:font,size:size,lang:lang,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  let cover(t,translated-statement:false)=page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    set text(lang:"en")
    align(center,compact({
      v(1in)
      if has(t){t}
      v(1.18fr)
      if translated-statement and present("other-title-statement"){src("other-title-statement")}else{
        [A Dissertation]
        linebreak()
        [Presented to the Faculty of the Graduate School]
        linebreak()
        [of]
        linebreak()
        [Yale University]
        linebreak()
        [in Candidacy for the Degree of]
        linebreak()
        [Doctor of Philosophy]
      }
      v(1fr)
      if has(author){
        [by]
        linebreak()
        author
      }
      if has(adviser) or (has(chair) and chair!=adviser){
        v(line)
        if has(adviser){[Dissertation Adviser: #adviser]}
        if has(chair) and chair!=adviser{
          if has(adviser){linebreak()}
          [Committee Chair: #chair]
        }
      }
      if has(year){v(line);[#month #year]}
      v(6pt)
    }))
  })
  if has(alt-title){cover(alt-title,translated-statement:true)}
  cover(meta.title)
  if substantial{
    page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
      set text(lang:"en")
      v(3in)
      align(center,compact({
        if named and (has(cy) or has(author)){
          if has(cy) and has(author){[© #cy by #author]}else if has(cy){[© #cy]}else{[© #author]}
          linebreak()
        }
        [All rights reserved.]
      }))
    })
  }
  show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    set text(size:size,weight:if it.numbering==none{"regular"}else{"bold"})
    align(if it.level==1{center}else{left},it)
  })
  let title(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  let front(k,t,listed:false)=if present(k){title(t,listed:listed);src(k);next()}
  let outline-compact(sel,depth:5)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry:set block(above:leading)
    outline(title:none,target:sel,depth:depth,indent:18pt)
  }
  let list(t,sel)=context if query(sel).len()>0{
    title(t,listed:true)
    outline-compact(sel)
    next()
  }
  if substantial{
    set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
    counter(page).update(3)
    next()
    if present("abstract"){
      set text(lang:"en")
      v(44pt)
      align(center,compact({
        [Abstract]
        v(line)
        if has(meta.title){meta.title;v(line)}
        if has(author){author;v(line)}
        if has(year){year}
      }))
      v(leading)
      src("abstract")
      next()
    }
    if present("abstract-other"){
      v(44pt)
      align(center,compact({
        abstract-word
        if has(alt-title){v(line);alt-title}
        if has(author){v(line);author}
        if has(year){v(line);year}
      }))
      v(leading)
      src("abstract-other")
      next()
    }
    if present("lay-summary"){
      v(44pt)
      title([Lay Summary])
      src("lay-summary")
      next()
    }
    if ("acknowledgements","dedication","preface","abbreviations","symbols","introduction","body","conclusion","appendix").any(present) or bib{
      title(toc-word)
      outline-compact(heading.where(outlined:true))
      next()
    }
    if named{
      front("acknowledgements",ack-word,listed:true)
      front("dedication",dedication-word,listed:true)
    }
    front("preface",preface-word,listed:true)
    list(lot-word,figure.where(kind:table,outlined:true))
    list(lof-word,figure.where(kind:image,outlined:true))
    front("abbreviations",abbr-word,listed:true)
    front("symbols",symbol-word,listed:true)
    set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
    counter(page).update(1)
    next()
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#counter(heading).get().first().#n]}else{"1"})
    show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#counter(heading).get().first().#n]}else{"1"})
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    let chapters(c)=for x in seq(c){
      if major(x){next()}
      x
    }
    set heading(numbering:(..n)=>if n.pos().len()==1{[#chapter-word #n.pos().first()]}else{numbering("1.1",..n.pos())},supplement:chapter-word)
    show heading.where(level:1):it=>{
      if chapter-fig and it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
      }
      it
    }
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1,intro-word)}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1,conclusion-word)}
      src("conclusion")
    }
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[#appendix-word #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:appendix-word)
      show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
      show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#numbering("A",counter(heading).get().first()).#n]}else{"1"})
      if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
      chapters(src("appendix"))
    }
    if bib{
      next()
      title(bib-word,listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
  }

  if (not has(alt-title)) and ("other-title-statement",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text("The translated title statement needs a title page in the other language. Enter Other-language title in the manuscript settings to review the second title page."))
  }
}
