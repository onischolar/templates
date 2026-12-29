#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let lang=m("lang_code",d:"es")
  let tr(es,en,pt)=if lang=="en"{en}else if lang=="pt"{pt}else{es}
  let mode=m("document_mode",d:"main")
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(top:25mm,bottom:25mm,left:30mm,right:30mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri",)+latin-sans,size:10pt,lang:lang,top-edge:10pt,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:2.2pt,spacing:14.4pt)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,sticky:true,above:14.4pt,below:2.2pt)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading.where(level:1):set block(below:14.4pt)
  show heading.where(level:2):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:3):it=>[#h(35.4pt)#strong(it.body). ]
  show heading.where(level:4):it=>[#h(35.4pt)#strong(emph(it.body)). ]
  show heading.where(level:5):it=>[#h(35.4pt)#strong(emph(it.body)). ]
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  let art(n,b,t,x,note,fn)={
    if has(n) or has(t){
      block(width:100%,sticky:true,above:8pt,below:6pt,{
        set text(size:9pt,top-edge:9pt)
        set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
        align(left,[#strong(n)#if has(t){linebreak();emph(t)}])
      })
    }
    b
    if has(x){block(width:100%,text(size:9pt,x))}
    if has(note){block(width:100%,text(size:9pt,note))}
    if has(fn){fn}
  }
  show: oni-figures.with(layout:p=>art(p.number,p.body,p.title,p.translated,p.note,p.footnotes))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,top-edge:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.2pt,spacing:2.2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.2pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let kw(v)=v.sorted().join("; ")
  let kw-es(v)=v.split(";").filter(has).sorted().join("; ")
  let field(t,c)=if has(c){heading(numbering:none,t);c}
  let abstract(label,c,keywords-label,words,foreign:false)=if has(c) or has(words){
    set text(size:9pt,top-edge:9pt)
    set par(leading:2.2pt,spacing:8pt)
    if has(c){block(width:100%)[#strong(if foreign{emph(label)}else{label}) #c]}
    if has(words){block(width:100%)[#strong(if foreign{emph(keywords-label)}else{keywords-label}) #words]}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Anexo],[Appendix],[Apêndice]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Anexo],[Appendix],[Apêndice]) #counter(heading).display("A"). #h.body])
    }
    let doc=s("appendix")
    let parts=doc.at("children",default:(doc,))
    if not parts.any(it=>it.func()==heading and it.depth==1){heading(level:1,[])}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    doc
  }
  let collect-images(c)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((num:if n!=none{[#f.supplement #n]},body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ru-image>])
    }
    show figure.where(kind:table):none
    show table:none
    show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ru-source-note>])}
    pdf.artifact(c)
  }
  show footnote.entry:e=>context if mode!="figures" or not query(<ru-source-note>).any(x=>x.value==e.note.location()){e}
  if mode=="figures"{
    set footnote.entry(separator:none)
    align(left,par(justify: false, first-line-indent: 0pt, strong(meta.title)))
    context for (i,a) in query(<ru-image>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      art(a.num,align(center,a.body),a.title,a.translated,a.note,a.footnotes)
    }
    collect-images({s("body");s("figures");s("tables");appendix()})
  }else{
    block(width:100%,text(size:9pt,[Artículo Original / Article]))
    let title-main=if lang=="en" and has(m("title_es")){m("title_es")}else{meta.title}
    let title-en=if lang=="en" and has(m("title_es")){meta.title}else{m("title_en")}
    block(width:100%,sticky:true,below:10pt,par(justify: false, first-line-indent: 0pt, text(size:18pt,top-edge:18pt,weight:"bold",title-main)))
    if has(title-en) and title-en!=title-main{block(width:100%,sticky:true,par(justify: false, first-line-indent: 0pt, text(size:14pt,top-edge:14pt,weight:"bold",style:"italic",title-en)))}
    for a in people{block(width:100%,text(size:10pt,[
      #a.name
      #for u in a.at("affiliation_list",default:()){linebreak();u.name}
      #if has(a.at("email",default:"")){linebreak();a.email}
      #if has(a.at("orcid",default:"")){linebreak();a.orcid}
    ]))}
    if lang=="en"{
      abstract([Resumen:],s("abstract-es"),[Palabras clave:],kw-es(m("keywords_es")))
      abstract([Abstract:],if has(s("abstract-en")){[#s("abstract") #s("abstract-en")]}else{s("abstract")},[Keywords:],kw(meta.keywords_list),foreign:true)
    }else{
      let local=if lang=="es" and has(s("abstract-es")){[#s("abstract") #s("abstract-es")]}else{s("abstract")}
      abstract(tr([Resumen:],[Abstract:],[Resumo:]),local,tr([Palabras clave:],[Keywords:],[Palavras-chave:]),kw(meta.keywords_list))
      if lang!="es" and (has(s("abstract-es")) or has(m("keywords_es"))){abstract([Resumen:],s("abstract-es"),[Palabras clave:],kw-es(m("keywords_es")))}
      abstract([Abstract:],s("abstract-en"),[Keywords:],kw(meta.keywords_en_list),foreign:true)
    }
    if has(s("body")){pagebreak(weak:true);oni-run-in-headings(s("body"),levels:(3,4,5))}
    s("figures")
    s("tables")
    field(tr([Financiamiento],[Funding],[Financiamento]),if meta.is_blind{s("funding-blind")}else{s("funding")})
    let conflict=if meta.is_blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")}
    field(tr([Conflicto de intereses],[Competing interests],[Conflito de interesses]),if has(conflict){conflict}else if m("no_conflict",d:false){tr([Los autores no tienen conflictos de intereses.],[The authors have no competing interests.],[Os autores não têm conflitos de interesses.])})
    if not meta.is_blind{
      field(tr([Declaración de autoría],[Author contributions],[Declaração de autoria]),s("author-contributions"))
      field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))
    }
    if has(s("bib_manual")) or slots.bib_entries.len()>0{
      heading(numbering:none,tr([Referencias bibliográficas],[Bibliographical References],[Referências bibliográficas]))
      s("bib_manual")
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:35.45pt,leading:2.2pt,entry-spacing:2.2pt)
    }
    appendix()
  }
}
