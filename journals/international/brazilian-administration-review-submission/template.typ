#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let en=meta.lang_code=="en"
  let tr(en,pt)=if meta.lang_code=="en"{en}else{pt}
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named and mode!="summary"{meta.authors}else{()}
  let lead=8pt
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
    if p.kind==table{p.captions;p.body}else{p.body;p.captions}
    if p.note!=none{block(width:100%,above:6pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  let title(x)=if has(x){block(width:100%,above:6pt,below:9pt,sticky:true,align(center,strong(x)))}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let chunks(c)=if not has(c){()}else{
    let out=()
    let run=[]
    for el in c.at("children",default:(c,)){
      if el.func()==parbreak or artwork-node(el){
        if has(run){out+=((body:run,art:false),);run=[]}
        if artwork-node(el){out+=((body:el,art:true),)}
      }else{run+=el}
    }
    if has(run){out+=((body:run,art:false),)}
    out
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let inline-artwork(c)=context{
    let primary=chunks(c)
    let external=("tables","figures").map(k=>chunks(s(k))).flatten()
    if external.len()==0 and not primary.any(x=>x.art){c;return}
    let records=primary+external
    let observed=query(<bar-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bar-inline-art>])}
        f
      }
      records.at(i).body
      parbreak()
    }
    for i in range(primary.len()){
      if destinations.at(i)==none{emit(i)}
      for k in range(records.len()).filter(k=>destinations.at(k)==i){emit(k)}
    }
    for i in range(primary.len(),records.len()).filter(i=>destinations.at(i)==none){emit(i)}
  }
  let people()=if named{
    for a in authors{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("email",default:"")){block(a.email)}
    }
  }
  let abs()={
    if has(s("abstract")) or ("objective","methods","results","conclusion").any(k=>has(s("abstract-"+k))){
      heading(numbering:none,tr([Abstract],[Resumo]))
      s("abstract")
      for (key,label) in (("objective",tr([Objective],[Objetivo])),("methods",tr([Methods],[Métodos])),("results",tr([Results],[Resultados])),("conclusion",tr([Conclusions],[Conclusões]))){
        if has(s("abstract-"+key)){block(width:100%)[#strong(label): #s("abstract-"+key)]}
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt)[#strong(tr([Keywords:],[Palavras-chave:])) #meta.keywords_list.join("; ")]}
  }
  let summary-page()={
    set text(size:10pt)
    set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show heading:set text(size:10pt,weight:"bold")
    show heading:set block(above:6pt,below:3pt)
    title(tr([Summary Page],[Página de resumo]))
    for (k,t) in (
      ("summary-objectives",tr([Research objectives],[Objetivos da pesquisa])),
      ("summary-theory",tr([Theoretical framework],[Referencial teórico])),
      ("summary-methodology",tr([Methodological design/approach],[Delineamento metodológico])),
      ("summary-findings",tr([Main findings],[Principais resultados])),
      ("summary-limitations",tr([Research limitations],[Limitações da pesquisa])),
      ("summary-contributions",tr([Contributions to knowledge, practice and/or public policy],[Contribuições ao conhecimento, à prática e/ou às políticas públicas])),
    ){section(k,t)}
    if has(s("summary-keywords")){section("summary-keywords",tr([Keywords],[Palavras-chave]))}
    else if meta.keywords_list.len()>0{heading(numbering:none,tr([Keywords],[Palavras-chave]));meta.keywords_list.join("; ")}
  }
  let cover()={
    title(tr([Cover letter],[Carta de apresentação]))
    title(meta.title)
    if named{
      people()
      if has(g("article_type")){block(g("article_type"))}
      section("cover-letter",tr([Letter],[Carta]))
      section("acknowledgements",tr([Acknowledgments],[Agradecimentos]))
      section("author-contributions",tr([Author contributions (CRediT)],[Contribuições de autoria (CRediT)]))
      section("conflicts",tr([Conflicts of interest],[Conflitos de interesse]))
    }
    section("open-science",tr([Open science statement],[Declaração de ciência aberta]))
    section("ai-use",tr([AI use],[Uso de IA]))
  }
  let metadata()={
    title(tr([Submission information],[Informações de submissão]))
    if named{section("funding",tr([Funding],[Financiamento]))}
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Data availability],[Disponibilidade de dados]))
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ethics],[Ética]))
    if not named{section("anonymous-conflicts",tr([Conflicts of interest],[Conflitos de interesse]))}
  }
  let summary-filled=("summary-objectives","summary-theory","summary-methodology","summary-findings","summary-limitations","summary-contributions","summary-keywords").any(k=>has(s(k)))
  let cover-filled=(named and ("cover-letter","acknowledgements","author-contributions","conflicts").any(k=>has(s(k)))) or ("open-science","ai-use").any(k=>has(s(k)))
  let meta-filled=(named and ("funding","data-availability","ethics").any(k=>has(s(k)))) or ("anonymous-data-availability","anonymous-ethics","anonymous-conflicts").any(k=>has(s(k)))
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([References],[Referências]))
    render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
  }
  if mode=="summary"{summary-page();return}
  if mode=="cover"{cover();return}
  if mode=="metadata"{metadata();return}
  title(meta.title)
  people()
  abs()
  inline-artwork(s("body"))
  if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(cuts.len(),1)){
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        let letter=numbering("A",i+1)
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Appendix],[Apêndice]))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#tr([Appendix],[Apêndice]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Additional material],[Material adicional])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  refs()
  if mode=="complete"{
    if summary-filled{pagebreak(weak:true);summary-page()}
    if cover-filled{pagebreak(weak:true);cover()}
    if meta-filled{pagebreak(weak:true);metadata()}
  }else{
    if summary-filled{block(text(style:"italic",tr([The required separate summary is in the Summary Page export.],[O resumo separado está na exportação Página de resumo.])))}
    if cover-filled{block(text(style:"italic",tr([The cover letter and its statements are in the Cover letter export.],[A carta e suas declarações estão na exportação Carta de apresentação.])))}
    if meta-filled{block(text(style:"italic",tr([Submission metadata are in the Submission information export.],[Os dados estão na exportação Informações de submissão.])))}
  }
}
