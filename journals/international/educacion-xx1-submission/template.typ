#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:22.5mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("Calibri","Carlito")+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:5mm,all:true),leading:7.98pt,spacing:7.98pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:rgb("#4154a7"))
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:18pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt,weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show ref:it=>if it.element!=none and it.element.func()==heading {link(it.target,it.element.body)}else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt)
  show figure.caption:it=>context{
    if it.kind in (image,table){
      block(width:100%,sticky:it.position==top,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show:oni-figures
  let title()={
    if has(meta.title){block(width:100%,below:6pt,sticky:true,text(font:("Georgia",)+latin-serif,size:22pt,fill:rgb("#4154a7"),meta.title))}
    if has(g("title_en")){block(width:100%,above:12pt,below:6pt,sticky:true,text(font:("Georgia",)+latin-serif,size:16pt,fill:rgb("#4154a7"),g("title_en")))}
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
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if available("abstract"){block(width:100%,below:6pt,sticky:true,strong(text(fill:rgb("#4154a7"),"RESUMEN")));s("abstract")}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:12pt,[#strong(text(fill:rgb("#4154a7"),"Palabras clave:")) #meta.keywords_list.join(", ")])}
    if available("abstract-en"){block(width:100%,above:12pt,below:6pt,sticky:true,strong(text(fill:rgb("#4154a7"),"ABSTRACT")));s("abstract-en")}
    if has(g("keywords_en")){block(width:100%,above:6pt,below:12pt,[#strong(text(fill:rgb("#4154a7"),"Keywords:")) #g("keywords_en")])}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[Referencias bibliográficas]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:7.98pt,entry-spacing:7.98pt,hanging-indent:0.5in)}else{s("bib_manual")}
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
  if mode=="title"{title();identity()}
  else if mode=="supplement"{title();supplementary();references()}
  else if mode=="graphical-abstract"{title();s("graphical-abstract")}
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
    references();appendix()
    if mode=="complete"{supplementary();sect("Resumen gráfico","graphical-abstract");if named{sect("Carta de presentación","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([El material suplementario se entrega por separado.])}
      if available("graphical-abstract"){block([El resumen gráfico se entrega por separado.])}
      if named and available("cover-letter"){block([La carta de presentación acompaña al envío.])}
    }
  }
}
