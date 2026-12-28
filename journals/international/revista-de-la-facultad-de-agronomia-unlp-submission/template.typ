#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rica=false
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es").split("-").first()
  let tr(es,en,pt)=if l=="en"{en}else if l=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let people=if blind{()}else{m("authors",default:())}
  let leading=if rica{15.6pt}else{1.8pt}
  let spacing=leading+6pt
  let labels=(es:[Resumen],en:[Abstract],pt:[Resumo])
  let keylabels=(es:[Palabras clave:],en:[Keywords:],pt:[Palavras-chave:])
  let title=m("title")
  let ts=(es:if l=="es"{title}else{m("title_es")},en:if l=="en"{title}else{m("title_en")},pt:if l=="pt"{title}else{m("title_pt")})
  let other=if l=="en"{if has(ts.es) or has(s("abstract-es")){"es"}else{"pt"}}else{"en"}
  let keys(k)=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else{m("keywords_"+k)}
  let abs(k)=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right,header:if mode=="main" and has(m("short_title")){align(right,text(size:9pt,m("short_title")))}else{none})
  set text(font:if rica{latin-serif}else{("Arial",)+latin-sans},size:12pt,lang:l,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,first-line-indent:0pt,leading:leading,spacing:spacing)
  set heading(numbering:none)
  show heading:set block(width:100%,above:spacing+7pt,below:leading+3pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,align(if rica{center}else{left},upper(h.body)))
  show heading.where(level:2):h=>block(width:100%,align(if rica{center}else{left},text(size:11pt,weight:"bold",upper(h.body))))
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"bold")
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if mode=="main" and m("line_numbers",default:true)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set table(stroke:none)
  show table: t=>align(center,t)
  show table:set par(leading:5pt,first-line-indent:0pt)
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]),numbering:"1")
  set figure(gap:6pt)
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      let cap=if has(p.title){block(width:100%,sticky:p.kind==table,above:6pt,below:6pt,[#strong(p.number). #p.title])}else{none}
      if p.kind==table{cap;p.body}else{p.body;cap}
      if has(p.translated){block(width:100%,p.translated)}
      if has(p.note){block(width:100%,p.note)}
      p.footnotes
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};p.footnotes}
  })
  let field(label,v)=if has(v){heading(numbering:none,label);v}
  let title-lines()={
    for k in (l,other){
      if has(ts.at(k)){
        block(width:100%,sticky:true,above:6pt,below:6pt,align(center,text(weight:"bold",lang:k,if rica{upper(ts.at(k))}else{ts.at(k)})))
      }
    }
  }
  let people-info()=if people.len()>0{
    let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(af).flatten().dedup()
    block(width:100%,{
      for (i,a) in people.enumerate(){
        if i>0{[; ]}
        a.name
        if af(a).len()>0{super(af(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(","))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%)[#super(numbering("a",i+1)) #u]}
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:],[Correspondência:]) #m("correspondence")]}
  }
  let abstracts()={
    for k in (l,other,..("es","en","pt").filter(k=>k not in (l,other) and has(abs(k)))){
      let a=abs(k);let ks=keys(k)
      if has(a) or has(ks){
        set text(lang:k)
        if has(a){heading(numbering:none,labels.at(k));a;parbreak()}
        if has(ks){block(width:100%)[#strong(keylabels.at(k)) #if rica{lower(ks)}else{ks}]}
      }
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Anexo],[Appendix],[Anexo]))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Anexo],[Appendix],[Anexo]) #counter(heading).display("A") #h.body])
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referencias],[References],[Referências]))
    render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
  }
  let declaration()={
    set par(leading:3pt,spacing:7pt)
    set text(size:12pt,lang:"es")
    heading(numbering:none,[Declaración unificada])
    title-lines()
    people-info()
    if not blind{
      [Marque las declaraciones antes de firmar.]
      field([Declaración de autoría y originalidad],s("author-contributions"))
      parbreak()
      [□ Autoría, originalidad y exclusividad de evaluación confirmadas.]
      parbreak()
      [□ Permisos de terceros obtenidos cuando corresponde.]
      parbreak()
      [□ Responsabilidad de las personas autoras confirmada.]
      heading(numbering:none,[Autorización de cesión no exclusiva de derechos])
      [□ Primera publicación y licencia CC BY-NC-SA 4.0.]
      parbreak()
      [□ Cesión no exclusiva y gratuita; responsabilidad ante reclamos de terceros.]
      parbreak()
      [□ Depósito en SEDICI y difusión autorizados.]
      heading(numbering:none,[Declaración de conflicto de intereses])
      [□ Sin conflictos de intereses.]
      if has(s("conflict-of-interest")){parbreak();s("conflict-of-interest")}
      heading(numbering:none,[Declaración de uso de inteligencia artificial generativa (IAG)])
      [Uso de IAG: Sí □  No □]
      if has(s("ai-disclosure")){parbreak();s("ai-disclosure")}
      parbreak()
      [□ Validación y responsabilidad del contenido.]
      parbreak()
      [□ Sin datos sensibles ni inéditos; uso de imágenes declarado.]
      parbreak()
      [□ No se generaron citas ni referencias; política de IA aceptada.]
      v(12mm)
      line(length:70%,stroke:.5pt)
      block(width:100%)[Firma y aclaración del autor de correspondencia: #m("correspondence")]
      if has(m("place_date")){block(width:100%)[Lugar y fecha: #m("place_date")]}
      if has(m("signatory_id")){block(width:100%)[Documento de identidad: #m("signatory_id")]}
      if has(m("author_role")){block(width:100%)[Cargo: #m("author_role")]}
    }
  }
  
  if mode=="declaration"{declaration()}
  else{
    if not blind and people.len()>0{title-lines();people-info();pagebreak(weak:true)}
    title-lines()
    if has(m("short_title")){block(width:100%)[#tr([Título abreviado:],[Short title:],[Título abreviado:]) #m("short_title")]}
    abstracts()
    s("body");s("tables");s("figures")
    field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"))
    if not blind{
      field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
      if rica{field(tr([Uso de inteligencia artificial],[Use of artificial intelligence],[Uso de inteligência artificial]),s("ai-disclosure"))}
    }
    refs()
    if not blind{
      if not rica{field(tr([Declaración de autoría],[Author contributions],[Declaração de autoria]),s("author-contributions"))}
      else if has(s("author-contributions")){block(width:100%,tr([La contribución de autoría se presenta en la exportación Carta de autoría.],[Author contributions are provided in the Authorship letter export.],[As contribuições estão na exportação Carta de autoria.]))}
      if has(s("conflict-of-interest")) or (not rica and has(s("ai-disclosure"))){block(width:100%,tr([Las declaraciones se presentan en la exportación independiente de la declaración.],[Statements are provided in the separate declaration export.],[As declarações estão na exportação independente.]))}
    }
    appendix()
  }
}
