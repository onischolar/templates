#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let l=m("lang",default:"es").split("-").first()
  let tr(es,en,pt)=if l=="en"{en}else if l=="pt"{pt}else{es}
  let blind=m("is_blind",default:false)
  let mode=m("document_mode",default:"main")
  let people=if blind{()}else{m("authors",default:())}
  let leading=15.6pt
  let spacing=leading+6pt
  let labels=(es:[Resumen],en:[Abstract],pt:[Resumo])
  let keylabels=(es:[Palabras clave:],en:[Keywords:],pt:[Palavras-chave:])
  let title=m("title")
  let ts=(es:if l=="es"{title}else{m("title_es")},en:if l=="en"{title}else{m("title_en")},pt:if l=="pt"{title}else{m("title_pt")})
  let other=if l=="en"{if has(ts.es) or has(s("abstract-es")) or has(m("keywords_es")) or not has(ts.pt){"es"}else{"pt"}}else{"en"}
  let keys(k)=if k==l{m("keywords_list",default:()).join(", ")}else if k=="en"{m("keywords_en_list",default:()).join(", ")}else{m("keywords_"+k)}
  let abs(k)=if k==l{(s("abstract"),s("abstract-"+k)).filter(has).dedup().join([ ])}else{s("abstract-"+k)}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:l,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:false,first-line-indent:0pt,leading:leading,spacing:spacing)
  set heading(numbering:none)
  show heading:set block(width:100%,above:spacing+7pt,below:leading+3pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>block(width:100%,align(center,upper(h.body)))
  show heading.where(level:2):h=>block(width:100%,align(left,text(size:12pt,weight:"bold",h.body)))
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"bold")
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Tabela]),numbering:"1")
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
        block(width:100%,sticky:true,above:6pt,below:6pt,align(center,text(weight:"bold",lang:k,ts.at(k))))
      }
    }
  }
  let people-info()=if people.len()>0{
    let af(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    let units=people.map(af).flatten().dedup()
    block(width:100%,{
      for (i,a) in people.enumerate(){
        if i>0{[, ]}
        a.name
        if has(m("correspondence")) and m("correspondence").contains(a.name){super("*")}
        if af(a).len()>0{super(af(a).map(u=>numbering("1",units.position(x=>x==u)+1)).join(","))}
      }
    })
    for (i,u) in units.enumerate(){block(width:100%)[#super(numbering("1",i+1)) #u]}
    for a in people{
      if has(a.at("email",default:"")){block(width:100%)[#a.name: #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:],[Correspondência:]) #m("correspondence")]}
  }
  let abstracts()={
    for k in (l,other){
      let a=abs(k);let ks=keys(k)
      if has(a) or has(ks){
        set text(lang:k)
        set par(leading:1.8pt,spacing:7.8pt)
        if has(a){heading(numbering:none,labels.at(k));a;parbreak()}
        if has(ks){block(width:100%)[#strong(keylabels.at(k)) #ks]}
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
    heading(numbering:none,tr([Declaración de originalidad],[Declaration of originality],[Declaração de originalidade]))
    title-lines()
    people-info()
    if not blind{
      if has(s("originality-declaration")){s("originality-declaration");parbreak()}
      [□ Importancia científica del artículo y autorización de coautoría para su envío.]
      parbreak()
      [□ Originalidad, permisos de material de terceros y exclusividad de envío.]
      parbreak()
      [□ Confirmación de revisión y conformidad con la versión final.]
      if has(m("place_date")){block(width:100%)[#tr([Lugar y fecha:],[Place and date:],[Local e data:]) #m("place_date")]}
      for a in people{
        block(width:100%,breakable:false,[
          #v(14mm)
          #line(length:75%,stroke:.5pt)
          #block(width:100%)[#tr([Nombre y firma:],[Name and signature:],[Nome e assinatura:]) #a.name]
        ])
      }
    }
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rgac-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rgac-art>])
    content
  }
  let replay()=context{
    for item in query(<rgac-art>).map(x=>x.value){
      pagebreak(weak:true)
      let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:item.kind==table,align(center,[#strong(item.num) #linebreak() #item.title]))}else{none}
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
    abstracts()
    capture({s("body");s("tables");s("figures")})
    field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"))
    if not blind{
      field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    }
    refs()
    if not blind{
      if has(s("originality-declaration")){block(width:100%,tr([La declaración de originalidad se presenta en su exportación independiente.],[The originality declaration is in its separate export.],[A declaração de originalidade está na exportação própria.]))}
    }
    capture(appendix());replay()
  }
}
