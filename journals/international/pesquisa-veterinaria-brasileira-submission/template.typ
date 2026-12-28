#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lang=meta.lang_code
  let tr(en,pt)=if lang=="pt"{pt}else{en}
  let type-name=g("article_type",d:"research")
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let lead=1.5pt
  set page(paper:"a4",margin:2cm,numbering:none)
  set text(font:("Cambria",)+latin-serif,size:10pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:3pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:10pt,below:3pt,sticky:true,upper(h.body))
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set table(align:left+top,inset:(x:4pt,y:2pt))
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=section(if named{k}else{"anonymous-"+k},label)
  let header()={
    block(width:100%,align(center,text(size:14pt,weight:"bold",meta.title)))
    if named{
      let unit(a)=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; ")
      let corr=authors.position(a=>a.at("corresponding",default:false))
      let rows=authors.enumerate().map(((i,a))=>[#a.name#if has(unit(a))or has(a.at("email",default:""))or has(a.at("orcid",default:"")){footnote([#unit(a)#if has(a.at("email",default:"")){[; ];underline(a.email)}#if has(a.at("orcid",default:"")){[; ];link("https://orcid.org/"+a.orcid)}])}#if i==corr or corr==none and i==0{text("*")}])
      if rows.len()>0{block(width:100%,align(center,rows.join([, ])))}
    }
  }
  let abs-block(code,title,label,keys,keyslabel)={
    let content=s("abstract-"+code)
    if lang==code and has(s("abstract")){content=if has(content) and content!=s("abstract"){s("abstract")+parbreak()+content}else{s("abstract")}}
    if has(content)or has(keys){
      heading(numbering:none,label)
      set text(lang:code)
      if code=="en"{
        let heading-parts=(if named{g("abstract_authors")}else{""},g("citation_year")).filter(has).join(" ")
        if has(heading-parts){heading-parts;[. ]}
        if has(title){strong(title);[. ]}
        if named and has(g("research_address")){g("research_address");[. ]}
      }else if has(title){strong(title);[. ]}
      if has(content){content;parbreak()}
      if has(keys){block(width:100%,above:3pt)[#strong(keyslabel) #keys]}
    }
  }
  let abstracts()={
    let second=g("second_abstract",d:"pt")
    abs-block("en",if lang=="en"{meta.title}else{g("title_en")},[ABSTRACT],if lang=="en"{meta.keywords_list.join(", ")}else{meta.keywords_en_list.join(", ")},[INDEX TERMS:])
    abs-block(second,if lang==second{meta.title}else{g("title_"+second)},if second=="es"{[RESUMEN]}else{[RESUMO]},if lang==second{meta.keywords_list.join(", ")}else{g("keywords_"+second)},if second=="es"{[TÉRMINOS DE INDEXACIÓN:]}else{[TERMOS DE INDEXAÇÃO:]})
    let other=if second=="pt"{"es"}else{"pt"}
    if has(s("abstract-"+other)) or lang==other{abs-block(other,if lang==other{meta.title}else{g("title_"+other)},if other=="es"{[RESUMEN]}else{[RESUMO]},if lang==other{meta.keywords_list.join(", ")}else{g("keywords_"+other)},if other=="es"{[TÉRMINOS DE INDEXACIÓN:]}else{[TERMOS DE INDEXAÇÃO:]})}
  }
  let refs()=if has(s("bibliography"))or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apêndice]))
    show heading.where(level:1):h=>context block(width:100%,above:10pt,below:3pt,sticky:true)[#tr([Appendix],[Apêndice]) #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body]
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]}
    s("appendix")
  }
  let supplemental()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");section("supplementary-statement",[Supplementary material statement]);section("supplementary-material",tr([Supplementary material],[Material suplementar]));appendix()}
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: if f.kind==table {[Table]}else{[Fig.]}, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<pvb-art>])
    if mode == "main" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#f.supplement #numbering(f.numbering,n) — #if f.kind==table {tr([see the table after the figure captions.],[veja a tabela após as legendas.])}else{tr([see Figure captions; upload the original figure file.],[veja as legendas e envie o arquivo original da figura.])}]))
    }
  }
  let artwork(kind:none,legends:false,images-only:false)=context {
    let entries=query(<pvb-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    if legends and entries.len()>0{heading(numbering:none,tr([Figure captions],[Legendas das figuras]))}
    for (index,i)in entries.enumerate(){
      if not legends and index>0 {pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let cap=block(width:100%,above:6pt,below:6pt,sticky:i.kind==table)[#strong[#i.supplement #numbering(i.numbering,i.n).] #if i.title!=none{i.title}]
      if i.kind==table {set footnote(numbering:"a");cap;i.body}
      else if legends{cap}
      else if mode=="figures" or images-only{align(center,i.body)}
      else{i.body;cap}
      if mode!="figures" and not images-only{
        if i.translated!=none{block(i.translated)}
        if i.note!=none{block(i.note)}
        i.footnotes
      }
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
    let items = query(<pvb-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, [#i.supplement #numbering(i.numbering,i.n) — #if i.kind==table {tr([see the table after the figure captions.],[veja a tabela após as legendas.])}else{tr([see Figure captions; upload the original figure file.],[veja as legendas e envie o arquivo original da figura.])}]))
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
  let capture-files()={
    show figure.where(kind:image):f=>record(f,external:true)
    show figure.where(kind:table):f=>record(f,external:true)
    s("tables")
    s("figures")
  }
  let capture()={
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    body-with-markers(s("body"))
    capture-files()
  }
  let quiet-capture()={
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<pvb-hidden-note>])}
    capture()
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context{if not query(<pvb-hidden-note>).any(x=>x.value==e.note.location()){e}}
  if mode=="cover-letter"{if named{header();section("cover-letter",tr([Cover letter],[Carta de apresentação]))}}
  else if mode=="supplement"{supplemental()}
  else if mode in ("figures","tables","captions"){
    quiet-capture()
    if mode=="figures"{artwork(kind:image)}
    else if mode=="tables"{artwork(kind:table)}
    else{artwork(kind:image,legends:true)}
  }else{
    header()
    abstracts()
    {show figure.where(kind:image):record;show figure.where(kind:table):record;body-with-markers(s("body"))}
    safe("ethics-statement",tr([Ethical approval],[Aprovação ética]))
    if named{section("acknowledgements",tr([Acknowledgements],[Agradecimentos]));section("funding",tr([Funding],[Financiamento]))}
    let co=s(if named{"competing-interests"}else{"anonymous-competing-interests"})
    if has(co)or has(s("body")){
      heading(numbering:none,tr([Conflict of interest statement],[Declaração de conflito de interesses]))
      if has(co){co}else if g("competing_status")=="none"{tr([The authors declare no conflict of interest.],[Os autores declaram não haver conflito de interesses.])}
    }
    if named{section("author-contributions",tr([CRediT author statement],[Contribuição dos autores]))}
    safe("data-availability",tr([Data availability statement],[Disponibilidade de dados]))
    safe("ai-declaration",tr([AI declaration],[Declaração de uso de IA]))
    refs()
    capture-files()
    artwork(kind:image,legends:true)
    artwork(kind:table)
    if mode=="complete"{
      context if query(<pvb-art>).any(m=>m.value.kind==image){pagebreak(weak:true);artwork(kind:image,images-only:true)}
      supplemental()
      if named{section("cover-letter",tr([Cover letter],[Carta de apresentação]))}
    }else{
      if has(s("appendix"))or has(s("supplementary-material"))or has(s("supplementary-statement")){block(tr([Appendices and supplementary files are available in Supplementary material.],[Os apêndices e arquivos suplementares estão em Material suplementar.]))}
      if named and has(s("cover-letter")){block(tr([The cover letter is available in its separate export.],[A carta de apresentação está disponível na exportação correspondente.]))}
    }
  }
}
