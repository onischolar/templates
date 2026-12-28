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
  let lead=15.6pt
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,region:if lang=="pt"{"BR"}else{none},top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete") {n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabela],[Tabla]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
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
      if has(s("body")) or has(s("acknowledgements")) or has(s("funding")) { heading([Acknowledgments]);s("acknowledgements");if has(s("funding")){parbreak();s("funding")} }
      if has(s("body")) or has(s("data-availability")){heading([Data availability]);s("data-availability");parbreak()}
      section("author-contributions",tr([Authors’ contributions],[Contribuição dos autores],[Contribución de los autores]))
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"S1.1",supplement:tr([Appendix],[Apêndice],[Apéndice]))
    show heading.where(level:1):h=>context {block(width:100%,above:lead,below:lead,sticky:true)[#tr([Appendix],[Apêndice],[Apéndice]) #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]}
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1) {heading([Additional material])}
    s("appendix")
  }
  let references-list()=if has(s("bibliography"))or has(s("bib_manual")){
    heading(tr([References],[Referências],[Referencias]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: if f.kind==table { [Table] } else { f.supplement }, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<amazon-art>])
    if mode == "main" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#[Insert] #f.supplement #numbering(f.numbering, n) #[here.]]))
    }
  }
  let artwork() = context {
    for (index,i) in query(<amazon-art>).map(x => x.value).filter(x=>mode=="complete" or mode=="main" and x.kind==table or mode=="figures" and x.kind==image).enumerate() {
      if index>0 or mode in ("main","complete") { pagebreak(weak: true) }
      set par(first-line-indent:0pt,leading:if i.kind==table{1.8pt}else{lead},spacing:if i.kind==table{1.8pt}else{lead},justify:false)
      let cap = block(width: 100%, above: 6pt, below: 6pt, sticky: i.kind == table)[#strong[#i.supplement #numbering(i.numbering, i.n).] #if i.title != none { i.title }]
      if i.kind == table { cap; i.body } else { i.body; cap }
      if i.translated != none { block(i.translated) }
      if i.note != none { block(i.note) }
      i.footnotes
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
    let items = query(<amazon-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, [#[Insert] #i.supplement #numbering(i.numbering, i.n) #[here.]]))
    let result = []
    for paragraph in groups {
      result += paragraph + parbreak()
      let targets = references(paragraph)
      if mode == "main" {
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
    if mode == "main" { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let abstracts()={
    block(width:100%,align(center,strong(meta.title)))
    section("abstract",[Abstract])
    field([Keywords:],meta.keywords_list.join("; "))
    let target=g("translation_language",d:"pt")
    {
      set text(lang:target,region:if target=="pt"{"BR"}else{none})
      if has(g("title_translation")){block(width:100%,align(center,strong(g("title_translation"))))}
      section("abstract-translation",if target=="pt"{[Resumo]}else{[Resumen]})
      field(if target=="pt"{[Palavras-chave:]}else{[Palabras clave:]},g("keywords_translation"))
    }
  }
  let narrative()=if has(s("body")){
    if g("article_type",d:"article")=="short"{
      show heading:h=>text(weight:"regular",style:"normal")[#h.body. ]
      body-with-markers(oni-run-in-headings(s("body"),levels:range(1,10)))
    }else{body-with-markers(s("body"))}
  }
  let capture-files()={
    show figure.where(kind:image):f=>record(f,external:true)
    show figure.where(kind:table):f=>record(f,external:true)
    s("tables");s("figures")
  }
  let figure-legends()=context{
    let items=query(<amazon-art>).map(x=>x.value).filter(x=>x.kind==image)
    if items.len()>0{
      heading([Figure Legends])
      for i in items{
        block(width:100%,above:lead,below:lead)[#strong[#i.supplement #numbering(i.numbering,i.n).] #if i.title!=none{i.title}]
        if i.translated!=none {block(i.translated)}
        if i.note!=none {block(i.note)}
      }
      if mode=="main"{block([Original figures are submitted separately and are available in the Figures export.])}
    }
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-material",[Supplementary Material])
    appendix()
  }
  if mode=="figures"{set footnote.entry(separator:none)}
  show footnote.entry:e=>context{if not query(<amazon-hidden-note>).any(x=>x.value==e.note.location()){e}}
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title-page();section("cover-letter",[Cover letter])}}
  else if mode=="supplement"{if g("article_type",d:"article")=="short"{block([Supplementary material is not accepted for Short Communications. This is a checking copy.])};supplemental()}
  else if mode=="figures"{
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<amazon-hidden-note>])}
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      narrative();capture-files()
    }
    artwork()
  }else{
    if mode=="complete"{title-page();if has(s("body"))or has(s("abstract")){pagebreak(weak:true)}}
    abstracts()
    if mode=="main" and named and authors.len()>0{block([Author information, acknowledgments and data availability are in the separate Title page export.])}
    {
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      narrative()
    }
    if not named {section("anonymous-data-availability",[Data availability])}
    safe("competing-interests",[Conflict of Interest])
    references-list()
    capture-files()
    figure-legends()
    artwork()
    if has(s("appendix"))or has(s("supplementary-material")){
      if mode=="complete"{supplemental()}
      else if g("article_type",d:"article")=="short"{block([Supplementary material is not permitted for Short Communications; its contents remain in the complete checking copy.])}
      else{block([Supplementary material is available in the separate Supplementary material export.])}
    }
    if named and has(s("cover-letter")){if mode=="complete"{section("cover-letter",[Cover letter])}else{block([The cover letter is available in its separate export.])}}
  }
}
