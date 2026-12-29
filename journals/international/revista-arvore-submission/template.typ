#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let lang=meta.lang_code
  let tr(en,pt)=if lang=="pt"{pt}else{en}
  let lead=8.7pt
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:tr([Figura],[Figure]),table:tr([Tabela],[Table])))
  set document(title:meta.title,author:if mode!="main"{authors.map(a=>a.name)}else{()},keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,region:if lang=="pt"{"BR"}else{none},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1.25cm,all:true))
  set par.line(numbering:if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete","accepted"){n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:h=>context {
    let title=if h.depth==1 {upper(h.body)}else{h.body}
    let numbered=h.numbering!=none
    let indent=if numbered {calc.min(h.depth - 1,3)*1.25cm}else{0pt}
    block(width:100%,above:lead,below:lead,sticky:true,inset:(left:indent),{
      if numbered {grid(columns:(1.25cm,1fr),numbering(h.numbering,..counter(heading).at(h.location())),title)}
      else {title}
    })
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabela]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(Eq. 1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let section(k,label)=if has(s(k)) {heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=section(if named{k}else{"anonymous-"+k},label)
  let field(label,v)=if has(v){block(width:100%)[#strong(label) #v]}
  let author-info(show-title:true)=if named {
    if show-title {block(width:100%,align(center,par(justify: false, first-line-indent: 0pt, strong(meta.title))))}
    let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
    let corr=authors.position(a=>a.at("corresponding",default:false))
    let rows=authors.enumerate().map(((i,a))=>{
      let ns=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
      [#a.name#super(ns.join(","))#if i==corr or corr==none and i==0 {text("*")}#if has(a.at("orcid",default:"")){[ #text(size:9pt,link("https://orcid.org/"+a.orcid))]}]
    })
    if rows.len()>0 {rows.join([, ]);parbreak()}
    for (i,u)in units.enumerate(){block(width:100%)[#super(str(i+1))#u]}
    let a=authors.at(if corr==none{0}else{corr},default:(:))
    field(tr([Corresponding author:],[Autor para correspondência:]),a.at("email",default:""))
  }
  let private-info()=if named{
    section("acknowledgements",tr([Acknowledgments],[Agradecimentos]))
    section("funding",tr([Funding],[Financiamento]))
    section("author-contributions",tr([Author contributions],[Contribuição dos autores]))
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apêndice]))
    show heading.where(level:1):h=>context {block(width:100%,above:lead,below:lead,sticky:true)[#tr([Appendix],[Apêndice]) #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]}
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1){heading([Additional material])}
    s("appendix")
  }
  let refs()=if has(s("bibliography"))or has(s("bib_manual")){
    heading(tr([REFERENCES],[REFERÊNCIAS]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-material",tr([Supplementary material],[Material suplementar]))
    appendix()
  }
  let language-page(code,title,label,kw)= {
    let body=s("abstract-"+code)
    let primary=if lang==code{s("abstract")}else{none}
    let keys=if code=="en" and meta.keywords_en_list.len()>0{meta.keywords_en_list.join("; ")}else if has(g("keywords_"+code)){g("keywords_"+code)}else if lang==code{meta.keywords_list.join("; ")}else{""}
    if has(title)or has(body)or has(primary)or has(keys){
      set text(lang:code,region:if code=="pt"{"BR"}else{none})
      set par(first-line-indent:0pt)
      if has(title){block(width:100%,align(center,par(justify: false, first-line-indent: 0pt, strong(if g("title_case",d:"upper")=="upper"{upper(title)}else{title}))))}
      if code=="pt" and mode in ("complete","accepted"){author-info(show-title:false)}
      if has(body)or has(primary){block(width:100%,above:lead,inset:(left:1.25cm),strong(label));if has(primary){primary;parbreak()};if has(body)and body!=primary{body;parbreak()}}
      if has(keys){
        block(width:100%,inset:(left:1.25cm),strong(kw))
        keys
        parbreak()
      }
    }
  }
  let abstracts()={
    let pt=if lang=="pt"{meta.title}else{g("title_pt")}
    let en=if lang=="en"{meta.title}else{g("title_en")}
    language-page("pt",pt,[Resumo],[Palavras-chave:])
    language-page("en",en,[Abstract],[Keywords:])
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<arvore-art>])
    if mode in ("main","accepted") and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#tr([Insert],[Inserir aqui]) #f.supplement #numbering(f.numbering, n)#if lang!="pt"{[ here]}.]))
    }
  }
  let artwork() = context {
    for (index,i) in query(<arvore-art>).map(x => x.value).enumerate() {
      if index>0 or mode in ("main","complete","accepted") { pagebreak(weak: true) }
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let cap = block(width: 100%, above: 6pt, below: 6pt, sticky: i.kind == table)[#strong[#i.supplement #numbering(i.numbering, i.n) –] #if i.title != none { i.title }]
      if i.kind == table {
        cap
        if i.translated!=none {block(sticky:i.kind==table)[#strong[#if i.kind==table{tr([Tabela],[Table])}else{tr([Figura],[Figure])} #numbering(i.numbering,i.n) –] #i.translated]}
        i.body
      }else{
        i.body
        cap
        if i.translated!=none {block(sticky:i.kind==table)[#strong[#if i.kind==table{tr([Tabela],[Table])}else{tr([Figura],[Figure])} #numbering(i.numbering,i.n) –] #i.translated]}
      }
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
    let items = query(<arvore-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = if not has(c){()}else{c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)}
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, [#tr([Insert],[Inserir aqui]) #i.supplement #numbering(i.numbering, i.n)#if lang!="pt"{[ here]}.]))
    let result = []
    for paragraph in groups {
      result += paragraph + parbreak()
      let targets = references(paragraph)
      if mode in ("main","accepted") {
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
    if mode in ("main","accepted") { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let prose-note(f)=context {
    pdf.artifact([#metadata(f.location())<arvore-inline-note>])
    [ (#tr([Footnotes are not accepted; incorporate this note:],[Notas de rodapé não são aceitas; incorpore esta nota:]) #f.body)]
  }
  set footnote.entry(separator:none)
  show footnote.entry:e=>context {if not query(<arvore-inline-note>).any(x=>x.value==e.note.location()){e}}
  let capture-files()={
    show figure.where(kind:image):f=>record(f,external:true)
    show figure.where(kind:table):f=>record(f,external:true)
    s("tables")
    s("figures")
  }
  if mode=="author-information"{author-info();private-info()}
  else if mode=="cover-letter"{if named{author-info();section("cover-letter",tr([Cover letter],[Carta ao editor]))}}
  else if mode=="supplement"{supplemental()}
  else{
    {show footnote:prose-note;abstracts()}
    if mode=="main" and named and authors.len()>0{block(tr([Author details are supplied in the submission system and in Author information.],[Os dados dos autores são informados no sistema de submissão e na exportação Dados dos autores.]))}
    {
      show figure.where(kind:image):record
      show figure.where(kind:table):record
      show footnote:prose-note
      body-with-markers(s("body"))
    }
    safe("data-availability",tr([Data availability],[Disponibilidade de dados]))
    safe("competing-interests",tr([Conflict of interest],[Conflito de interesses]))
    if mode in ("complete","accepted"){private-info()}
    else if named and ("acknowledgements","funding","author-contributions").any(k=>has(s(k))){block(tr([Acknowledgments, funding, and author contributions are supplied after acceptance. See Author information.],[Agradecimentos, financiamento e contribuições são informados após o aceite. Consulte Dados dos autores.]))}
    refs()
    capture-files()
    artwork()
    if has(s("appendix"))or has(s("supplementary-material")){
      if mode=="complete"{supplemental()}else{block(tr([The additional material is available in Supplementary material.],[O conteúdo adicional está na exportação Material suplementar.]))}
    }
    if named and has(s("cover-letter")){if mode=="complete"{section("cover-letter",tr([Cover letter],[Carta ao editor]))}else{block(tr([The cover letter is available in its separate export.],[A carta ao editor está na exportação própria.]))}}
  }
}
