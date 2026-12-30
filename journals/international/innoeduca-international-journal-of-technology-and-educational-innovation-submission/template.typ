#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let es=meta.lang_code.starts-with("es")
  let lng(esp,eng)=if es{esp}else{eng}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let orange=rgb("#96472B")
  let burgundy=rgb("#882D33")
  let title-es=if es{meta.title}else{g("title_es")}
  let title-en=if es{g("title_en")}else{meta.title}
  let extra-es=if es and g("title_es")!=meta.title{g("title_es")}else{""}
  let extra-en=if not es and g("title_en")!=meta.title{g("title_en")}else{""}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:bottom+right,
    header:pdf.artifact(move(dy:13.9pt,block(width:100%,{
      set text(font:("Trebuchet MS",)+latin-sans,size:10pt,style:"italic")
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
      move(dx:-54pt,[Innoeduca. International Journal of Technology and Educational Innovation])
      parbreak()
      move(dx:-54pt,text(size:8.5pt,style:"normal")[ISSN: 2444-2925])
    }))))
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,justify:true,first-line-indent:(amount:17pt,all:false))
  set block(spacing:5.65pt)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",ns.pos().first())}else{ns.pos().map(str).join(".")})
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:19.85pt,below:8.5pt,sticky:true)
  show heading.where(level:1):set text(size:18pt,weight:"bold",fill:orange)
  show heading.where(level:1):set block(above:22.7pt,below:22.85pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,weight:"bold",fill:black)
  show heading.where(level:3):set text(size:14pt,weight:"regular",style:"italic",fill:black)
  show heading.where(level:4):set text(size:11pt,weight:"bold",style:"italic",fill:black)
  set figure(numbering:"1",gap:5.65pt)
  show figure.where(kind:image):set figure(supplement:[Fig])
  show figure.where(kind:table):set figure(supplement:lng([TABLA],[TABLE]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context if c.kind in (image,table){
    block(width:100%,sticky:true,align(center,{
      set text(size:9pt,weight:"bold")
      set par(justify:false,first-line-indent:0pt,leading:3pt)
      [#text(fill:orange)[#c.supplement #c.counter.display(c.numbering).] #c.body]
    }))
  }else{c}
  set table(align:left+top,inset:3pt,stroke:(x:none,y:.5pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(justify:false,first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:"(1)")
  let label14(txt)={
    show heading.where(level:1):set text(size:14pt,weight:"bold",fill:orange)
    show heading.where(level:1):set block(above:5.65pt,below:5.65pt,sticky:true)
    heading(level:1,numbering:none,outlined:false,txt)
  }
  let titles()={
    v(28.35pt)
    block(width:100%,inset:(left:-28.35pt,right:56.35pt),{
      set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:6pt)
      if has(title-es){block(width:100%,text(size:36pt,fill:rgb("#404040"),title-es))}
      if has(extra-es){block(width:100%,text(size:36pt,fill:rgb("#404040"),extra-es))}
      if has(title-en){block(width:100%,text(size:24pt,style:"italic",fill:burgundy,title-en))}
      if has(extra-en){block(width:100%,text(size:24pt,style:"italic",fill:burgundy,extra-en))}
      pdf.artifact(line(length:90%,stroke:(paint:orange,thickness:1pt,dash:"dashed")))
    })
  }
  let identity()=if named{
    block(width:100%,inset:(left:-21.3pt,right:63.4pt),{
      set text(size:10pt)
      set par(justify:false,first-line-indent:0pt,leading:2.5pt,spacing:2pt)
      for a in people{
        block(width:100%,{
          if has(a.at("orcid",default:"")){let url=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};text(fill:rgb("#4D7C2D"),link(url));linebreak()}
          strong(a.name)
          let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
          if units.len()>0{linebreak();text(fill:orange,units.join("; "))}
          if has(a.at("address",default:"")) and a.address not in units{linebreak();text(fill:orange,a.address)}
          if has(a.at("present_address",default:"")){linebreak();text(fill:orange,[#lng([Dirección actual],[Present address]): #a.present_address])}
          if has(a.at("email",default:"")){linebreak();text(fill:rgb("#555555"),link("mailto:"+a.email,a.email))}
          if has(a.at("note",default:"")){linebreak();a.note}
        })
      }
      if has(s("author-biography")){label14(lng([Biografía],[Biography]));s("author-biography")}
      if has(s("author-note")){s("author-note")}
    })
  }
  let section-abstract(la,contents,keys,key-label,fields)={
    if contents.filter(has).len()>0 or fields.any(x=>has(s(x.at(0)))) or has(keys){
      block(width:100%,inset:(left:-21.3pt,right:63.4pt),{
        set text(size:10pt)
        set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:3pt)
        if contents.filter(has).len()>0 or fields.any(x=>has(s(x.at(0)))){
          label14(la)
          for v in contents.filter(has){v;parbreak()}
          for (k,l) in fields{if has(s(k)){block(width:100%,[#strong[#l:] #s(k)])}}
        }
        if has(keys){block(width:100%,{set par(justify:false);[#text(size:14pt,weight:"bold",fill:orange,key-label) #keys]})}
      })
    }
  }
  let abstracts()={
    let ks=((if es{meta.keywords_list.join(", ")}else{""}),g("keywords_es")).filter(has).dedup().join("; ")
    let ke=((if not es{meta.keywords_list.join(", ")}else{""}),g("keywords_en")).filter(has).dedup().join("; ")
    section-abstract([RESUMEN],(if es{s("abstract")}else{[]},s("abstract-es")),ks,[PALABRAS CLAVE],(("abstract-es-introduction",[Introducción]),("abstract-es-methods",[Metodología]),("abstract-es-results",[Resultados]),("abstract-es-discussion",[Discusión])))
    section-abstract([ABSTRACT],(if not es{s("abstract")}else{[]},s("abstract-en")),ke,[KEYWORDS],(("abstract-en-introduction",[Introduction]),("abstract-en-methods",[Methodology]),("abstract-en-results",[Results]),("abstract-en-discussion",[Discussion])))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,lng([REFERENCIAS],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:7pt,entry-spacing:9.85pt,hanging-indent:14.15pt)}
    else{s("bib_manual")}
  }
  let nc=counter("innoeduca-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<ino-note>).any(m=>m.value.origin==e.note.location()){e}}
  let notes()=context{
    let entries=query(<ino-note>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      label14(lng([NOTAS],[NOTES]))
      for e in entries{block(width:100%,[#metadata(none)#label("ino-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  let declaration(k,label,required:false,absence:false,no-text:[],safe:false)={
    let v=if safe and not named{s(k+"-blind")}else{s(k)}
    if required or has(v) or absence{
      label14(label)
      if has(v){v;parbreak()}else if absence{no-text;parbreak()}
    }
  }
  let declared()={
    set text(size:10pt)
    set par(leading:2pt,justify:true,first-line-indent:0pt)
    declaration("ethics",lng([Investigaciones con seres humanos],[Research with human participants]),safe:true)
    declaration("competing-interests",lng([Declaración de conflicto de intereses],[Conflict of interest]),required:true,safe:true,absence:g("conflict_status")=="none",no-text:lng([Los autores declaran no tener conflictos de intereses.],[The authors declare no conflicts of interest.]))
    declaration("ai-declaration",lng([Uso de la Inteligencia Artificial],[Use of artificial intelligence]),required:true,safe:true,absence:g("ai_status")=="none",no-text:lng([No se ha utilizado inteligencia artificial en la elaboración del artículo.],[Artificial intelligence was not used in preparing the article.]))
    if meta.is_blind or has(s("author-contributions")) or has(s("author-contributions-blind")) or people.len()>1{
      label14(lng([Contribución de autores],[Author contributions]))
      if named and has(s("author-contributions")){s("author-contributions")}
      if has(s("author-contributions-blind")) and (not named or not has(s("author-contributions"))){s("author-contributions-blind")}
    }
    declaration("funding",lng([Financiación],[Funding]),required:true,safe:true,absence:g("funding_status")=="none",no-text:lng([El artículo no ha recibido financiación.],[The article did not receive funding.]))
    declaration("data-availability",lng([Disponibilidad de los datos],[Data availability]),required:true,safe:true)
    if named{declaration("acknowledgements",lng([Agradecimientos],[Acknowledgments]))}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[#lng([Apéndice],[Appendix]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:lng([Apéndice],[Appendix]))
      show heading.where(level:1):h=>{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);h}
      set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
      let c=s("appendix")
      if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1,lng([Apéndice],[Appendix]))}
      c
    }
  }
  let endnote(it)=context{
    nc.step()
    context{let i=nc.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<ino-note>#link(label("ino-note-"+str(i)),super(str(i)))]}
  }
  if mode=="title"{titles();identity();abstracts();return}
  if mode=="supplement"{titles();set figure(numbering:"S1");if has(s("supplementary")){label14(lng([Material suplementario],[Supplementary material]));s("supplementary")};return}
  {
    show footnote:endnote
    let front={titles();identity();abstracts()}
    context{
      let height=measure(front,width:150mm).height
      front
      if (has(s("body")) or has(s("tables")) or has(s("figures"))) and height<=247mm{
        pagebreak(weak:true)
        v(14.6pt)
      }
    }
    counter(heading).update(0)
    show heading.where(level:1):h=>{show text:it=>upper(it);h}
    s("body");s("tables");s("figures")

  }
  notes()
  refs()
  if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")){declared()}
  if has(s("appendix")){show footnote:endnote;appendix()}
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);label14(lng([Material suplementario],[Supplementary material]));s("supplementary")}
  else if has(s("supplementary")){block(lng([El material suplementario se presenta por separado.],[Supplementary material is supplied separately.]))}
}
