#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es-MX").split("-").first()
  let pick(es,en,pt,fr)=if l=="en"{en}else if l=="pt"{pt}else if l=="fr"{fr}else{es}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let authors=if blind{()}else{m("authors",default:())}
  let title=m("title")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Aptos",)+latin-sans,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:3.87pt,spacing:9.87pt)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:13pt,fill:rgb("#222A35"))
  show heading:set block(width:100%,sticky:true,above:21.87pt,below:9.87pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:4):set text(style:"italic",size:12pt)
  show heading.where(level:5):set text(style:"italic",size:12pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:pick([Figura],[Figure],[Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:pick([Tabla],[Table],[Tabela],[Tableau]))
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:9.87pt,below:5pt,align(center,[#strong(p.number) #linebreak() #emph(p.title)]))
      }
      if has(p.translated){block(width:100%,align(center,emph(p.translated)))}
      p.body
      if has(p.note){block(width:100%,above:5pt,text(size:11pt,style:"italic",p.note))}
      p.footnotes
    }else{p.body; if has(p.caption){p.caption}; if has(p.note){p.note}; p.footnotes}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  let nc=counter("relime-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:none
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<relime-note>#link(label("relime-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    let rows=query(<relime-note>).map(x=>x.value)
    if rows.len()>0 or has(s("notes")){
      heading(numbering:none,pick([Notas],[Notes],[Notas],[Notes]))
      for row in rows{
        block(width:100%,[#metadata(none)#label("relime-note-"+str(row.n))#(row.n). #row.body])
      }
      s("notes")
    }
  }
  let info(label,value)=if has(value){
    heading(numbering:none,label)
    value
  }
  let titles()={
    if has(title){block(width:100%,above:12pt,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",fill:rgb("#323E4F"),title)))}
    let tt=if l=="en"{m("title_es")}else{m("title_en")}
    if has(tt){block(width:100%,below:12pt,sticky:true,align(center,text(size:14pt,weight:"bold",fill:rgb("#8496B0"),tt)))}
  }
  let people()=if not blind{
    for a in authors{
      block(width:100%,sticky:true,align(right,emph(a.name)))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      let contact=(units.join(", "),a.at("email",default:""),a.at("orcid",default:"")).filter(has).join(", ")
      if has(contact){block(width:100%,align(right,contact))}
    }
    if mode=="identification" and has(m("correspondence")){block(width:100%,align(right,[#strong(pick([Autor de correspondencia],[Corresponding author],[Autor de correspondência],[Auteur correspondant])) #linebreak() #m("correspondence")]))}
  }
  let abs-label=(es:[Resumen],en:[Abstract],pt:[Resumo],fr:[Résumé])
  let key-label=(es:[Palabras clave],en:[Keywords],pt:[Palavras-chave],fr:[Mots-clés])
  let one-abs(k,a,ks)=if has(a) or has(ks){
    block(width:100%,above:8pt,below:8pt,{
      set text(size:11pt,lang:k,fill:rgb("#323E4F"))
      set par(first-line-indent:0pt,leading:3.55pt,spacing:3.55pt)
      grid(columns:(72fr,28fr),column-gutter:8pt,
        inset:4pt,
        [#strong(abs-label.at(k)) #parbreak() #a],
        [#strong(key-label.at(k)) #parbreak() #ks]
      )
    })
  }
  let abstracts()={
    for k in ("es","en","pt","fr"){
      let a=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
      let ks=if k==l{m("keywords_list",default:()).join("; ")}else if k=="en"{m("keywords_en_list",default:()).join("; ")}else{m("keywords_"+k)}
      one-abs(k,a,ks)
    }
  }
  let declarations()=if not blind{
    info(pick([Declaración de contribución y autoría],[Author contributions],[Contribuição de autoria],[Contribution des auteurs]),s("author-contributions"))
    info(pick([Declaración de uso de IA],[AI use declaration],[Declaração de uso de IA],[Déclaration d’utilisation de l’IA]),m("ai_disclosure"))
    info(pick([Agradecimientos],[Acknowledgements],[Agradecimentos],[Remerciements]),s("acknowledgements"))
    info(pick([Financiamiento],[Funding],[Financiamento],[Financement]),s("funding"))
  }
  if mode=="identification"{
    titles();people();declarations()
  }else{
    {
      set page(margin:(top:60.1mm,bottom:25mm,x:25mm),header:align(center,text(size:10pt,fill:rgb("#323E4F"),[Revista Latinoamericana de Investigación en Matemática Educativa])))
      titles()
      people()
      abstracts()
    }
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){pagebreak(weak:true)}
    s("body");s("figures");s("tables")
    info(pick([Conclusiones],[Conclusions],[Conclusões],[Conclusions]),s("conclusions"))
    declarations()
    if has(s("bibliography")){
      heading(numbering:none,pick([Referencias],[References],[Referências],[Références]))
      render-bib(s("bibliography"),size:12pt,leading:3.87pt,entry-spacing:9.87pt,hanging-indent:.63cm)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:pick([Anexo],[Appendix],[Anexo],[Annexe]))
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[#pick([Anexo],[Appendix],[Anexo],[Annexe]) #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
    notes()
  }
}
