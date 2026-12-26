#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract-en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in ("",none){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in ("",none,[],[ ])
  let present(k)=has(src(k))
  let next()=pagebreak(weak:true)
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree")
  let year=get("year")
  let department=get("department")
  let major-name=get("major")
  let subplan=get("subplan")
  let chair=if named{get("chair")}else{""}
  let cochair=if named{get("cochair")}else{""}
  let chairs=(chair,cochair).filter(v=>has(v))
  let members=if named{get("members").split(regex(";\\s*")).filter(v=>v!="")}else{()}
  let committee=chairs+members
  let defend=if named{get("defense_date")}else{""}
  let article=get("document_form",default:"traditional")=="article"
  let docword=if doctor{"dissertation"}else{"thesis"}
  let size=12pt
  let leading=if get("spacing",default:"double")=="one-half"{8.7pt}else{15.6pt}
  let single=1.8pt
  let lang=get("lang",default:"en-US").split("-").first()
  let local=if lang=="es"{("Agradecimientos","Reconocimiento territorial","Dedicatoria","Índice","Lista de figuras","Lista de tablas","Lista de abreviaturas","Lista de símbolos","Resumen","Introducción","Conclusión","Apéndice","Referencias")}else{("ACKNOWLEDGEMENTS","LAND ACKNOWLEDGEMENT","DEDICATION","TABLE OF CONTENTS","LIST OF FIGURES","LIST OF TABLES","LIST OF ABBREVIATIONS","LIST OF SYMBOLS","ABSTRACT","INTRODUCTION","CONCLUSION","APPENDIX","REFERENCES")}
  let (ack,land,ded,toc,lof,lot,abbr,sym,ab,intro,concl,app,bibtitle)=local
  let b=present("bibliography") or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let content=("acknowledgements","land-acknowledgement","labor-acknowledgement","dedication","abbreviations","symbols","glossary","abstract","abstract-en","introduction","body","conclusion","endnotes","appendix").any(present) or b
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,lang:lang,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let compact(c)={
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let folio()=context align(right,counter(page).display("1"))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    align(center,compact({
      v(if doctor{76pt}else{82pt})
      if has(meta.title){upper(meta.title)}
      v(if doctor{25pt}else{27pt})
      if has(author){[by];v(25pt);author}
      v(25pt)
      line(length:156pt,stroke:.75pt)
      if has(author) or has(year){text(size:10pt,[Copyright © #author #year])}
      v(25pt)
      if doctor{[A Dissertation Submitted to the Faculty of the]}else{[A Thesis Submitted to the Faculty of the]}
      if has(department){v(25pt);upper(department)}
      v(25pt)
      [In Partial Fulfillment of the Requirements]
      v(14pt)
      [For the Degree of]
      if has(degree){v(25pt);upper(degree)}
      if has(major-name){
        v(14pt)
        if has(subplan){upper(major-name)}else{[WITH A MAJOR IN #upper(major-name)]}
      }
      if has(subplan){v(14pt);upper(subplan)}
      v(25pt)
      [In the Graduate College]
      v(25pt)
      [THE UNIVERSITY OF ARIZONA]
      if has(year){v(if doctor{45pt}else{30pt});year}
    }))
  })
  show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    set text(size:size,weight:if it.level<=2{"bold"}else{"regular"},style:if it.level==3{"italic"}else{"normal"})
    align(if it.level==1{center}else{left},it)
  })
  let title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,x)
  let front(k,x,listed:false)=if present(k){title(x,listed:listed);src(k);next()}
  let compact-outline(sel)={
    set par(leading:single,spacing:single,first-line-indent:0pt)
    show outline.entry:set block(above:leading)
    outline(title:none,target:sel,depth:6,indent:18pt)
  }
  let list(x,sel)=context if query(sel).len()>0{
    title(x,listed:true)
    compact-outline(sel)
    next()
  }
  let approval()={
    set text(lang:"en")
    compact({
      v(10pt)
      align(center,[THE UNIVERSITY OF ARIZONA#linebreak()GRADUATE COLLEGE])
      v(14pt)
      if doctor{
        [As members of the Dissertation Committee, we certify that we have read the dissertation prepared by: #author, titled: #meta.title and recommend that it be accepted as fulfilling the dissertation requirement#if has(degree){[ for the Degree of #degree]}.]
      }else{
        [As members of the Master’s Committee, we certify that we have read the thesis prepared by #author, titled #meta.title and recommend that it be accepted as fulfilling the requirements for the Master’s Degree.]
      }
      let many=committee.len()+chairs.len()>5
      let signature(n,chair-role:false)=block(width:100%,sticky:true,{
        v(if many{22pt}else{28pt})
        pad(left:55pt,{
          grid(columns:(1fr,108pt),column-gutter:12pt,align:left+top,
            block(width:100%,{
              line(length:100%,stroke:.5pt)
              if has(n){n}
              if chair-role{
                linebreak()
                if doctor{if chairs.len()>1{[Dissertation Committee Co-Chair]}else{[Dissertation Committee Chair]}}else{if chairs.len()>1{[Master’s Thesis Committee Co-Chair]}else{[Master’s Thesis Committee Chair]}}
                if has(department){linebreak();department}
              }
            }),
            if has(defend){text(size:10pt,[Date: #defend])}else{[Date: #line(length:50pt,stroke:.5pt)]}
          )
        })
      })
      for n in committee{signature(n)}
      v(22pt)
      [Final approval and acceptance of this #docword is contingent upon the candidate’s submission of the final copies of the #docword to the Graduate College.]
      v(14pt)
      if chairs.len()>1{[We hereby certify that we have read this #docword prepared under our direction and recommend that it be accepted as fulfilling the #docword requirement.]}
      else{[I hereby certify that I have read this #docword prepared under my direction and recommend that it be accepted as fulfilling the #docword requirement.]}
      for n in chairs{signature(n,chair-role:true)}
    })
  }
  if content{
    set page(numbering:"1",header:folio(),header-ascent:24pt,footer:none)
    counter(page).update(2)
    next()
    approval()
    next()
    if named{
      front("acknowledgements",ack)
      if present("land-acknowledgement"){title(land);compact(src("land-acknowledgement"));next()}
      front("labor-acknowledgement",[LABOR ACKNOWLEDGEMENT])
      front("dedication",ded)
    }
    if ("introduction","body","conclusion","appendix","abstract","abstract-en").any(present) or b{
      title(toc)
      compact-outline(heading.where(outlined:true))
      next()
    }
    list(lof,figure.where(kind:image,outlined:true))
    list(lot,figure.where(kind:table,outlined:true))
    front("abbreviations",abbr,listed:true)
    front("symbols",sym,listed:true)
    front("glossary",[GLOSSARY],listed:true)
    front("abstract",ab,listed:true)
    front("abstract-en",[ABSTRACT],listed:true)
    set table(align:left+top)
    show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
    set figure(gap:7pt)
    show figure:set block(above:leading,below:leading)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,compact(it)))
    show quote.where(block:true):it=>compact(it)
    show footnote.entry:it=>compact(it)
    let chapters(c)=for x in seq(c){if major(x){next()};x}
    set heading(numbering:if get("chapter_numbering",default:"numbered")=="numbered"{"1.1"}else{none},supplement:if lang=="es"{[Capítulo]}else{[Chapter]})
    counter(heading).update(0)
    if present("introduction"){
      if not seq(src("introduction")).any(major){heading(level:1,intro)}
      src("introduction")
      next()
    }
    if present("body"){chapters(src("body"))}
    if present("conclusion"){
      next()
      if not seq(src("conclusion")).any(major){heading(level:1,concl)}
      src("conclusion")
    }
    if present("endnotes"){next();title([ENDNOTES],listed:true);src("endnotes")}
    let emit-references()=if b{
      next()
      title(bibtitle,listed:true)
      render-bib(src("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
    }
    if article{emit-references()}
    if present("appendix"){
      next()
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[#app #numbering("A",n.pos().first()):]}else{numbering("A.1",..n.pos())},supplement:if lang=="es"{[Apéndice]}else{[Appendix]})
      if not seq(src("appendix")).any(major){heading(level:1)[SUPPLEMENTARY MATERIAL]}
      chapters(src("appendix"))
    }
    if not article{emit-references()}
  }
}
