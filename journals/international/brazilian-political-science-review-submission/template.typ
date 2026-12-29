#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right)
  let font=latin-serif
  set text(font:font,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:40mm),above:12pt,below:12pt,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:("Cambria",)+latin-serif,size:11pt,weight:"regular",style:"normal")
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[. ])
  show:oni-figures.with(layout:p=>{
    set text(font:("Cambria",)+latin-serif,size:11pt,weight:"regular",style:"normal")
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let cap=(if p.number!=none{p.number}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+if p.title!=none{p.title}else{[]}
    if has(cap){block(width:100%,above:6pt,below:4pt,sticky:true,align(left,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(left,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let field(t,v)=if has(v){block(width:100%)[#strong(t) #v]}
  let people()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)]
      for u in a.affiliation_list{if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    field(tr([Correspondência:],[Correspondence:],[Correspondencia:]),s("correspondence"))
  }
  let title(code,primary:false)={
    let t=if primary{meta.title}else{g("title_"+code)}
    if has(t){block(width:100%,above:6pt,below:8.7pt,sticky:true,align(center,text(weight:"bold",style:if primary{"normal"}else{"italic"},t)))}
  }
  let abstract(code,primary:false)={
    let a=if primary{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let k=(if primary{meta.keywords_list}else if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}).filter(w=>w!="").join("; ")
    set text(lang:code)
    set par(first-line-indent:0pt)
    if has(a){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Resumo:]}else if code=="es"{[Resumen:]}else{[Abstract:]}) #a]}
    if has(k){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #k]}
  }
  let languages=if lang=="pt"{("pt","en","es")}else if lang=="en"{("en","pt","es")}else{("es","en","pt")}
  let title-page()={
    title(lang,primary:true)
    if named{
      people()
      section("author-qualifications",tr([Biografia acadêmica],[Academic biography],[Biografía académica]))
      section("author-contributions",tr([Contribuição dos autores],[Author contributions],[Contribuciones de autoría]))
      section("funding",tr([Financiamento],[Funding],[Financiación]))
      section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
      section("conflicts",tr([Conflitos de interesse],[Competing interests],[Conflictos de interés]))
      section("ethics",tr([Ética],[Ethics],[Ética]))
      section("data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    }
  }
  let abs()={
    title(lang,primary:true)
    for code in languages{abstract(code,primary:code==lang)}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:2.5pt,entry-spacing:6pt,hanging-indent:12.7mm)
  }
  let record(f,external:false,group:"body")=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,external:external,group:group,target:f.at("label",default:none),numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<bpsr-art>])
    if mode=="main" and not external{
      block(width:100%,above:8.7pt,below:8.7pt,align(center,emph([#f.supplement #numbering(f.numbering,n) — #tr([inserir aqui.],[insert here.],[insertar aquí.])])))
    }
  }
  let capture(c,external:false,group:"body")={
    show figure.where(kind:image):f=>record(f,external:external,group:group)
    show figure.where(kind:table):f=>record(f,external:external,group:group)
    show figure.where(kind:"graph"):f=>record(f,external:external,group:group)
    show table:t=>context{
      pdf.artifact([#metadata((kind:table,n:none,external:external,group:group,target:none,numbering:none,supplement:[Tabela],body:t,title:none,translated:none,note:none,footnotes:[]))<bpsr-art>])
    }
    c
  }
  let artwork()=context{
    for x in query(<bpsr-art>).map(m=>m.value).filter(x=>mode=="complete" or mode=="tables" and x.kind==table or mode=="graphs" and x.group=="graphs" and x.kind!=table or mode=="figures" and x.kind==image and x.group!="graphs"){
      set text(font:("Cambria",)+latin-serif,size:11pt,weight:"regular",style:"normal")
      show strong:it=>it.body
      show emph:it=>it.body
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if x.title!=none{block(width:100%,above:8pt,below:4pt,sticky:true)[#x.supplement #numbering(x.numbering,x.n). #x.title]}
      x.body
      if x.translated!=none{block(above:4pt,x.translated)}
      if x.note!=none{block(above:4pt,x.note)}
      x.footnotes
    }
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let body-with-markers(c) = context {
    let items = query(<bpsr-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = if not has(c){()}else{c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)}
    let marker(i)=if i.n!=none{block(width:100%,above:8.7pt,below:8.7pt,align(center,[#i.supplement #numbering(i.numbering,i.n) — #tr([inserir aqui.],[insert here.],[insertar aquí.])]))}
    let result = []
    for paragraph in groups {
      result += paragraph + parbreak()
      let targets = references(paragraph)
      if mode=="main" {
        for target in targets.dedup() {
          let matching = range(items.len()).filter(i => items.at(i).target != none and items.at(i).target == target)
          if matching.len() == 1 and matching.first() not in used {
            let i = matching.first()
            result += marker(items.at(i))
            used += (i,)
          }
        }
      }
    }
    if mode=="main" { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let appendix-items(c)=if not has(c){()}else{
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    range(calc.max(cuts.len(),1)).map(i=>{
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      (content:pieces.slice(begin,end).join(),add:cuts.len()==0)
    })
  }
  let appendix()={
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:tr([Apêndice],[Appendix],[Apéndice])))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional])]}
        p.content
      }
    }
  }
  let supplements(with-refs:true)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  let safe-declarations()={
    section(if named{"conflicts"}else{"anonymous-conflicts"},tr([Conflitos de interesse],[Competing interests],[Conflictos de interés]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics],[Ética]))
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
  }
  let extra-art()={
    capture(s("tables"),external:true,group:"tables")
    capture(s("figures"),external:true,group:"figures")
    if has(s("graphs")){
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:"graph")).update(0)
      show figure.where(kind:image):set figure(kind:"graph",supplement:tr([Gráfico],[Graph],[Gráfico]))
      capture(s("graphs"),external:true,group:"graphs")
    }
  }
  if mode=="title"{title-page();return}
  if mode=="abstract"{abs();return}
  if mode=="supplement"{supplements();return}
  if mode in ("tables","graphs","figures"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<bpsr-hidden-note>).any(m=>m.value==e.note.location()){e}}
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bpsr-hidden-note>])}
      capture(s("body"),external:true)
      extra-art()
    }
    artwork()
    return
  }
  title(lang,primary:true)
  if named{people()}
  if mode=="complete"{for code in languages{abstract(code,primary:code==lang)}}
  else if ("abstract","abstract-pt","abstract-en","abstract-es").any(k=>has(s(k))) or meta.keywords_list.len()>0{block(emph(tr([O resumo e as palavras-chave estão na exportação Resumo.],[The abstract and keywords are in the Abstract export.],[El resumen y las palabras clave están en la exportación Resumen.])))}
  capture(body-with-markers(s("body")))
  section("conclusions",tr([Conclusões],[Conclusions],[Conclusiones]))
  safe-declarations()
  if named and ("author-qualifications","author-contributions","funding","acknowledgements").any(k=>has(s(k))){block(emph(tr([Os dados e as declarações de autoria estão em Title Page.],[Author details and declarations are in the Title Page export.],[Los datos de autoría están en Title Page.])))}
  extra-art()
  context{if mode=="main" and query(<bpsr-art>).len()>0{block(emph(tr([Os gráficos, tabelas e figuras estão nas exportações correspondentes.],[Tables, graphs and figures are in the corresponding exports.],[Las tablas, gráficos y figuras están en sus exportaciones correspondientes.]))) }}
  refs()
  if mode=="complete"{artwork();supplements(with-refs:false);if named{pagebreak(weak:true);title-page()}}
  else if has(s("appendix")) or has(s("supplementary-material")){block(emph(tr([Os apêndices e materiais suplementares estão na exportação Material suplementar.],[Appendices and supplementary materials are in the Supplement export.],[Los apéndices y materiales complementarios están en la exportación Material complementario.])))}
}
