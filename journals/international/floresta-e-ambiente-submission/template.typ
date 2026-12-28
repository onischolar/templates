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
  let lead=15.6pt
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:if mode!="main"{authors.map(a=>a.name)}else{()},keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,region:if lang=="pt"{"BR"}else{none},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:0pt,all:true))
  set par.line(numbering:if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete","accepted"){n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabela]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let section(k,label)=if has(s(k)) {heading(numbering:none,label);s(k);parbreak()}
  let safe(k,label)=section(if named{k}else{"anonymous-"+k},label)
  let field(label,v)=if has(v){block(width:100%)[#strong(label) #v]}
  let author-info(show-title:true)=if named {
    if show-title {block(width:100%,align(center,strong(meta.title)))}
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
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-material",tr([Supplementary material],[Material suplementar]))
    appendix()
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
    let paragraphs=groups(c,artwork:true)
    let found=query(<floraminline-position>).map(m=>m.value)
    let occupied=query(<floraminline-main>).map(m=>m.value)
    let first=art.map(chunk=>paragraphs.position(p=>found.any(m=>m.key==chunk.key and m.index==chunk.index and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in occupied)))
    let emit(i)={
      let chunk=art.at(i)
      show figure:f=>context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<floraminline-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,p) in paragraphs.enumerate() {
      {
        show figure:f=>context { if f.has("label") { pdf.artifact([#metadata(f.label)<floraminline-main>]) }; f }
        p
      }
      parbreak()
      for k in range(art.len()).filter(k=>first.at(k)==i) { emit(k) }
    }
    for i in range(art.len()).filter(i=>first.at(i)==none) { emit(i) }
  }
  let abstracts()={
    block(width:100%,align(center,strong(meta.title)))
    if mode=="complete"{author-info(show-title:false)}
    section("abstract",[Abstract])
    field([Keywords:],meta.keywords_list.join("; "))
  }
  let body()=if has(s("body"))or has(s("tables"))or has(s("figures")){
    if g("article_type",d:"research")=="short"{
      show heading:h=>text(weight:"regular",style:"normal")[#h.body. ]
      put-inline(oni-run-in-headings(s("body"),levels:range(1,10)))
    }else{put-inline(s("body"))}
  }
  if mode=="author-information"{author-info();private-info()}
  else if mode=="cover-letter"{if named{author-info();section("cover-letter",[Cover letter])}}
  else if mode=="language-declaration"{if named{block(width:100%,align(center,strong(meta.title)));section("language-editing-declaration",[Language editing declaration])}}
  else if mode=="supplement"{supplemental()}
  else{
    abstracts()
    if mode=="main" and named and authors.len()>0{block([Author details are entered in the submission system and are available in Author information.])}
    body()
    safe("data-availability",[Data availability])
    safe("competing-interests",[Conflict of interest])
    refs()
    if mode=="complete"{private-info()}
    else if named and ("acknowledgements","funding","author-contributions").any(k=>has(s(k))){block([Acknowledgments, funding and contributions are entered in the submission system; see Author information.])}
    if has(s("supplementary-material"))or has(s("appendix")){
      if mode=="complete"{supplemental()}else{block([Additional data and appendices are available in Supplementary material.])}
    }
    if named and has(s("language-editing-declaration")){if mode=="complete"{section("language-editing-declaration",[Language editing declaration])}else{block([The language editing declaration is available in its separate export.])}}
    if named and has(s("cover-letter")){if mode=="complete"{section("cover-letter",[Cover letter])}else{block([The cover letter is available in its separate export.])}}
  }
}
