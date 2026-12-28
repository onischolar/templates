#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named { meta.authors } else { () }
  let lang=meta.lang_code
  let tr(en,pt,es)=if lang=="pt" {pt} else if lang=="es" {es}else{en}
  let lead=14.3pt
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:3cm,y:2.5cm),numbering:none,header:context{align(right,counter(page).display("1"))})
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:lang,region:if lang=="pt"{"BR"}else{none},top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],[Figura]))
  show figure.caption:set text(size:9pt)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabela],[Tabla]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let section(k,label)=if has(s(k)) { heading(numbering:none,label);s(k);parbreak() }
  let safe(k,label)=section(if named {k}else{"anonymous-"+k},label)
  let field(label,v)=if has(v){block(width:100%)[#strong(label) #v]}
  let title-page()={
    block(width:100%,align(center,strong(meta.title)))
    if named {
      let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
      let corr=authors.position(a=>a.at("corresponding",default:false))
      let rows=authors.enumerate().map(((i,a))=>{
        let ns=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
        [#a.name#super(ns.join(","))#if i==corr or corr==none and i==0 {text("*")}#if has(a.at("orcid",default:"")) { [ #text(size:9pt,link("https://orcid.org/"+a.orcid))] }]
      })
      if rows.len()>0 { rows.join([, ]);parbreak() }
      for (i,u)in units.enumerate(){block(width:100%)[#super(str(i+1))#u]}
      let a=authors.at(if corr==none{0}else{corr},default:(:))
      field(tr([Corresponding author:],[Autor para correspondência:],[Autor de correspondencia:]),a.at("email",default:""))
      field(tr([Professional address:],[Endereço profissional:],[Dirección profesional:]),g("correspondence_address"))
      section("author-contributions",tr([Authors’ contributions],[Contribuição dos autores],[Contribución de los autores]))
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apêndice],[Apéndice]))
    show heading.where(level:1):h=>context {block(width:100%,above:lead,below:lead,sticky:true)[#tr([Appendix],[Apêndice],[Apéndice]) #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]}
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1) {heading([Additional material])}
    s("appendix")
  }
  let references-list()=if has(s("bibliography"))or has(s("bib_manual")){
    heading(tr([References],[Referências],[Referencias]))
    render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let language-page(code,title,label,kw)= {
    let body=s("abstract-"+code)
    let primary=if lang==code{s("abstract")}else{none}
    let keys=if has(g("keywords_"+code)){g("keywords_"+code)}else if lang==code{meta.keywords_list.join("; ")}else if code=="en"{meta.keywords_en_list.join("; ")}else{ "" }
    if has(title)or has(body)or has(primary)or has(keys){
      set text(lang:code,region:if code=="pt"{"BR"}else{none})
      if has(title){block(width:100%,align(center,strong(title)))}
      if has(body)or has(primary){heading(numbering:none,label);if has(primary){primary;parbreak()};if has(body)and body!=primary{body;parbreak()}}
      field(kw,keys)
    }
  }
  let abstracts()={
    let en=if lang=="en"{meta.title}else{g("title_en")}
    let pt=if lang=="pt"{meta.title}else{g("title_pt")}
    language-page("en",en,[Abstract],[Keywords:])
    if has(pt)or has(s("abstract-pt"))or lang=="pt" and has(s("abstract")){pagebreak(weak:true)}
    language-page("pt",pt,[Resumo],[Palavras-chave:])
    if lang not in ("en","pt"){
      pagebreak(weak:true)
      block(width:100%,align(center,strong(meta.title)))
      if has(s("abstract")){section("abstract",[Resumen])};field([Palabras clave:],meta.keywords_list.join("; "))
    }
  }
  let capture(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<meteo-image>])
    if mode=="main" {
      block(width:100%,above:lead,below:lead,sticky:true,text(size:9pt)[#strong[#f.supplement #numbering(f.numbering,n).] #if p.title!=none { p.title }])
      if p.translated!=none { block(p.translated) }
      if p.note!=none { block(p.note) }
      block(tr([The image is available in the Figures export; submit the original image file separately.],[A figura está disponível na exportação de Figuras; envie o arquivo original separadamente.],[La imagen está disponible en la exportación de Figuras; envíe el archivo original por separado.]))
    }
  }
  let illustrations()=context {
    for (i,f) in query(<meteo-image>).map(x=>x.value).enumerate() {
      if i>0 { pagebreak(weak:true) }
      f.body
      block(width:100%,above:6pt,below:6pt,text(size:9pt)[#strong[#f.supplement #numbering(f.numbering,f.n).] #if f.title!=none { f.title }])
      if f.translated!=none { block(f.translated) }
      if f.note!=none { block(f.note) }
      f.footnotes
    }
  }
  let artwork-node(el) = el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and artwork-node(el) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let put-inline(c) = context {
    let art=("tables","figures").map(k=>groups(s(k),artwork:true).enumerate().map(((i,body))=>(key:k,index:i,body:body))).flatten()
    let paragraphs=groups(c)
    let found=query(<meteoinline-position>).map(m=>m.value)
    let occupied=query(<meteoinline-main>).map(m=>m.value)
    let first=art.map(chunk=>paragraphs.position(p=>found.any(m=>m.key==chunk.key and m.index==chunk.index and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in occupied)))
    let emit(i)={
      let chunk=art.at(i)
      show figure:f=>context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<meteoinline-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,p) in paragraphs.enumerate() {
      {
        show figure:f=>context { if f.has("label") { pdf.artifact([#metadata(f.label)<meteoinline-main>]) }; f }
        p
      }
      parbreak()
      for k in range(art.len()).filter(k=>first.at(k)==i) { emit(k) }
    }
    for i in range(art.len()).filter(i=>first.at(i)==none) { emit(i) }
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-material",tr([Supplementary material],[Material suplementar],[Material suplementario]))
    appendix()
  }
  if mode=="figures"{set footnote.entry(separator:none)}
  show footnote.entry:e=>context{if not query(<meteo-hidden-note>).any(x=>x.value==e.note.location()){e}}
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title-page();section("cover-letter",tr([Cover letter],[Carta de encaminhamento],[Carta de presentación]))}}
  else if mode=="supplement"{supplemental()}
  else if mode=="figures"{
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<meteo-hidden-note>])}
      show figure.where(kind:table):_=>[]
      show figure.where(kind:image):capture
      put-inline(s("body"))
    }
    illustrations()
  }else{
    if mode=="complete"{title-page();if has(s("abstract"))or has(s("body")){pagebreak(weak:true)}}
    abstracts()
    if has(s("body")){pagebreak(weak:true)}
    if mode=="main"and named and authors.len()>0{block(tr([Author information is available in the separate Title page export.],[Os dados dos autores estão na exportação da folha de rosto.],[Los datos de los autores están disponibles en la exportación de la portada.]))}
    if mode=="main" {show figure.where(kind:image):capture;put-inline(s("body"))}else{put-inline(s("body"))}
    safe("data-availability",tr([Data Availability Statement],[Disponibilidade de dados],[Disponibilidad de datos]))
    safe("ai-declaration",tr([AI Usage Statement],[Declaração de uso de IA],[Declaración de uso de IA]))
    safe("competing-interests",tr([Conflict of Interest],[Conflito de interesses],[Conflicto de intereses]))
    if named{
      section("funding",tr([Funding],[Financiamento],[Financiación]))
      if has(s("acknowledgements")){heading(tr([Acknowledgments],[Agradecimentos],[Agradecimientos]));s("acknowledgements");parbreak()}
      if mode=="main"and has(s("author-contributions")){block(tr([Author contributions are available in the Title page export.],[As contribuições dos autores estão na exportação da folha de rosto.],[Las contribuciones están disponibles en la exportación de la portada.]))}
    }
    references-list()
    if has(s("appendix"))or has(s("supplementary-material")){
      if mode=="complete"{supplemental()}else{block(tr([Supplementary content is available in its separate export.],[O conteúdo suplementar está na exportação de Material suplementar.],[El contenido suplementario está en la exportación de Material suplementario.]))}
    }
    if named and has(s("cover-letter")){if mode=="complete"{section("cover-letter",tr([Cover letter],[Carta de encaminhamento],[Carta de presentación]))}else{block(tr([The cover letter is available in its separate export.],[A carta de encaminhamento está na exportação própria.],[La carta está disponible en su exportación separada.]))}}
  }
}
