#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:12.5mm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:20mm,left:30mm,right:20mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:black)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading.where(level:1):it=>block(width:100%,sticky:true,upper(it.body))
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show ref:it=>if it.element!=none and it.element.func()==heading {link(it.target,it.element.body)}else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.caption:it=>context{
    if it.kind in (image,table){
      block(width:100%,sticky:it.position==top,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote:f=>{
    counter("ried-note").step()
    context{let n=counter("ried-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ried-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  show:oni-figures
  let title()={
    if has(meta.title){block(width:100%,below:6pt,sticky:true,text(size:17pt,weight:"bold",align(center,meta.title)))}
    if has(g("title_en")){block(width:100%,above:12pt,below:6pt,sticky:true,text(size:14pt,weight:"bold",align(center,g("title_en"))))}
  }
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let decl(t,k)={
    let safe=k+"-blind"
    if named and available(k){sect(t,k)}
    else if available(safe){sect(t,safe)}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name",default:"")){u.name}else{u.at("name_en",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Dirección actual",a.at("present_address",default:"")),("Departamento",a.at("department",default:"")),("Lugar",a.at("location",default:"")),("Dirección",a.at("address",default:"")),("Teléfono",a.at("phone",default:"")),("Correo",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Nota de autoría",a.at("note",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Correspondencia])}
    }
    sect("Notas de autoría","author-note");sect("Contacto","contact-details");sect("Dirección actual","present-address");sect("Biografías","biography")
  }
  let af()={
    set text(size:10pt)
    set par(first-line-indent:(amount:12.5mm,all:true),leading:1.5pt,spacing:1.5pt)
    if available("abstract"){block(width:100%,below:6pt,sticky:true,strong(text(fill:black,"Resumen")));s("abstract")}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:12pt,[#strong(text(fill:black,"Palabras clave:")) #meta.keywords_list.join("; ")])}
    if available("abstract-en"){block(width:100%,above:12pt,below:6pt,sticky:true,strong(text(fill:black,"Abstract")));s("abstract-en")}
    if has(g("keywords_en")){block(width:100%,above:6pt,below:12pt,[#strong(text(fill:black,"Keywords:")) #g("keywords_en")])}
  }
  let notes()=context{
    let n=query(selector(<ried-note>).before(here()))
    if n.len()>0{heading(numbering:none)[Notas];for a in n{block(width:100%,text(size:10pt,[#super(str(a.value.n)) #a.value.body]))}}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[Referencias]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:3mm)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Anexo A];s("appendix")}
    else{
      if cuts.first()>0{bits.slice(0,cuts.first()).join()}
      for (i,start) in cuts.enumerate(){
        let stop=cuts.at(i+1,default:bits.len())
        heading(numbering:none,[Anexo #numbering("A",i+1). #bits.at(start).body])
        bits.slice(start+1,stop).join()
      }
    }
  }
  let supplementary()={sect("Material suplementario","supplement");sect("Leyendas suplementarias","supplementary-caption")}
  if mode=="title"{title();identity();notes()}
  else if mode=="supplement"{title();supplementary();notes();references()}
  else if mode=="graphical-abstract"{title();s("graphical-abstract");notes()}
  else{
    title()
    if named{identity()}
    af()
    s("body");sect("Tablas","tables");sect("Figuras","figures");sect("Leyendas","figure-legends")
    if named{sect("Agradecimientos","acknowledgements");sect("Financiación","funding")}
    decl("Declaración de intereses","conflicts")
    decl("Declaración ética","ethics")
    decl("Disponibilidad de datos","data-availability")
    decl("Declaración sobre el uso de inteligencia artificial","ai-declaration")
    if named{sect("Declaración de contribución a la autoría según CRediT","author-contributions")}
    appendix()
    if mode=="complete"{supplementary();sect("Resumen gráfico","graphical-abstract");if named{sect("Carta de presentación","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([El material suplementario se entrega por separado.])}
      if available("graphical-abstract"){block([El resumen gráfico se entrega por separado.])}
      if named and available("cover-letter"){block([La carta de presentación acompaña al envío.])}
    }
    notes();references()
  }
}
