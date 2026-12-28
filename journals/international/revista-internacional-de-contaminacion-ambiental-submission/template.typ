#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let rica=true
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
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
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
  
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Tabela]),numbering:"I")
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
    heading(numbering:none,[Carta de autoría])
    title-lines()
    people-info()
    if not blind{
      block(width:100%,m("place_date"))
      if has(m("signatory_id")){block(width:100%)[Responsable del envío: #m("signatory_id")]}
      if has(m("author_role")){block(width:100%)[Cargo: #m("author_role")]}
      [Autoría]
      parbreak()
      [□ Participación intelectual en la investigación y el manuscrito.]
      parbreak()
      [□ No se omitió a ninguna persona autora.]
      parbreak()
      [□ Conformidad con las políticas editoriales y código de ética de RICA.]
      parbreak()
      [□ Conformidad con el arbitraje de doble ciego y su resolución editorial.]
      field([Contribución de cada autor al manuscrito],s("author-contributions"))
      field([Conflicto de intereses],s("conflict-of-interest"))
      field([Uso de inteligencia artificial],s("ai-disclosure"))
      if people.len()>0{
        v(8mm)
        grid(columns:(1fr,1fr),gutter:12mm,..people.map(a=>block(width:100%,breakable:false,[
          #v(16mm)
          #line(length:100%,stroke:.5pt)
          #block(width:100%)[Nombre, firma e institución: #a.name]
        ])))
      }
    }
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rica-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rica-art>])
    content
  }
  let replay()=context{
    for item in query(<rica-art>).map(x=>x.value){
      pagebreak(weak:true)
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:item.kind==table,[#strong(if item.kind==table{upper(item.num)}else{item.num}). #if item.kind==table{upper(item.title)}else{item.title}])}else{none}
      if item.kind==table{cap;item.body}else{align(center,item.body);cap}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  if mode=="declaration"{declaration()}
  else{
    title-lines()
    if not blind{people-info()}
    if has(m("short_title")){block(width:100%)[#tr([Título corto:],[Short title:],[Título abreviado:]) #m("short_title")]}
    abstracts()
    capture({s("body");s("tables");s("figures")})
    field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"))
    if not blind{
      if has(s("acknowledgements")) or has(s("ai-disclosure")){
        heading(numbering:none,tr([Agradecimientos],[Acknowledgments],[Agradecimentos]))
        s("acknowledgements")
        if has(s("ai-disclosure")){parbreak();s("ai-disclosure")}
      }
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    }
    refs()
    if not blind{
      if not rica{field(tr([Declaración de autoría],[Author contributions],[Declaração de autoria]),s("author-contributions"))}
      else if has(s("author-contributions")){block(width:100%,tr([La contribución de autoría se presenta en la exportación Carta de autoría.],[Author contributions are provided in the Authorship letter export.],[As contribuições estão na exportação Carta de autoria.]))}
      if has(s("conflict-of-interest")) or (not rica and has(s("ai-disclosure"))){block(width:100%,tr([Las declaraciones se presentan en la exportación independiente de la declaración.],[Statements are provided in the separate declaration export.],[As declarações estão na exportação independente.]))}
    }
    capture(appendix());replay()
  }
}
