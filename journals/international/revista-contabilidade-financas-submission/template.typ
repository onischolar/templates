#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let lang=meta.lang_code
  let en=lang=="en"
  let tr(pt,en)=if lang=="en"{en}else{pt}
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  show footnote:n=>[#text(style:"italic",tr([ (Nota no texto: ],[ (Note in text: ]))#n.body)]
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:10mm,all:true),justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:9pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>[#strong(h.body). ]
  show heading.where(level:5):h=>[#strong(emph(h.body)). ]
  show heading.where(level:4).or(heading.where(level:5)):set block(above:0pt,below:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]))
  set figure.caption(position:top,separator:linebreak())
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    if p.number!=none or p.title!=none{
      block(width:100%,above:9pt,below:4pt,sticky:true,align(left,[
        #if p.number!=none{strong(p.number);parbreak()}
        #if p.title!=none{emph(p.title)}
        #if p.translated!=none{parbreak();emph(p.translated)}
      ]))
    }
    p.body
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let title(t)=if has(t){block(width:100%,below:12pt,sticky:true,align(center,strong(t)))}
  let people()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in authors{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){block(u.name)}
      }
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let labels=(
    ("results-contributions",[Resultados e contribuições:],[Results and contributions:]),
    ("objective",[Objetivo:],[Objective:]),
    ("gap",[Lacuna:],[Gap:]),
    ("relevance",[Relevância:],[Relevance:]),
    ("impact",[Impacto:],[Impact:]),
    ("methodology",[Metodologia:],[Methodology:]),
  )
  let words(code)=if code==lang{meta.keywords_list.join(", ")}
    else if code=="en"{meta.keywords_en_list.join(", ")}
    else{g("keywords_pt")}
  let abstract(code)={
    let english=code=="en"
    let key=words(code)
    let base=if code==lang{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let structured=labels.any(((k,pt,en))=>has(s("abstract-"+code+"-"+k)))
    if has(base)or structured or has(key){
      set text(lang:code)
      set par(first-line-indent:0pt,justify:true)
      heading(numbering:none,if english{[Abstract]}else{[Resumo]})
      if has(base){base}
      for (k,pt,en) in labels{
        let body=s("abstract-"+code+"-"+k)
        if has(body){block(width:100%)[#strong(if english{en}else{pt}) #body]}
      }
      if has(base)and not structured{
        block(width:100%,text(style:"italic",if english{
          [The journal requires a structured abstract with six sections; complete the corresponding abstract fields before submission.]
        }else{
          [A revista exige resumo estruturado em seis tópicos; preencha os campos correspondentes antes da submissão.]
        }))
      }
      if has(key){
        block(width:100%)[#strong(if english{[Keywords:]}else{[Palavras-chave:]}) #key#if not str(key).ends-with("."){[.] }]
      }
    }
  }
  let ethics-line()=if (not named and g("ethics_reviewed",d:"unspecified")=="yes") or (named and has(g("ethics_code"))){
    block(width:100%)[CAAE #if named and has(g("ethics_code")){g("ethics_code")}else{[“xxxxxx”]}]
  }
  let metadata(include-code:true,include-ack:true)={
    heading(numbering:none,tr([Informações de submissão],[Submission information]))
    title(meta.title);people()
    if named{
      section("correspondence",tr([Correspondência],[Correspondence]))
      section("funding",tr([Financiamento],[Funding]))
      section("author-contributions",tr([Contribuições dos autores],[Author contributions]))
      if include-ack{section("acknowledgements",tr([Agradecimentos],[Acknowledgments]))}
    }
    if include-code{ethics-line()}
    section(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics]))
    section(if named{"conflicts"}else{"anonymous-conflicts"},tr([Conflitos de interesses],[Conflicts of interest]))
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability]))
    section("open-science",tr([Ciência aberta],[Open science]))
    section("ai-use",tr([Uso de IA],[AI use]))
  }
  let extended()={
    set text(lang:"pt",region:"BR")
    heading(numbering:none)[Resumo expandido]
    if en{title(g("title_pt"))}else{title(meta.title)}
    if has(s("extended-abstract")){s("extended-abstract")}
    for (k,t) in (
      ("context-relevance",[Contexto e relevância]),
      ("question-objective",[Questão e objetivo de pesquisa]),
      ("method",[Abordagem metodológica]),
      ("findings",[Principais resultados]),
      ("contributions",[Contribuições teóricas e práticas]),
      ("implications",[Mensagem central e implicações amplas]),
    ){
      section("extended-"+k,t)
    }
  }
  let extended-filled=has(s("extended-abstract")) or ("context-relevance","question-objective","method","findings","contributions","implications").any(k=>has(s("extended-"+k)))
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
  }
  if mode=="metadata"{metadata();return}
  if mode=="extended-abstract"{extended();return}
  title(meta.title)
  title(if en{g("title_pt")}else{g("title_en")})
  people()
  abstract(lang)
  abstract(if en{"pt"}else{"en"})
  if named and has(g("ethics_code")){ethics-line()}
  else if not named and g("ethics_reviewed",d:"unspecified")=="yes"{ethics-line()}
  if has(s("body")){oni-run-in-headings(s("body"))}
  s("tables")
  s("figures")
  if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        let letter=numbering("A",i+1)
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix]))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#tr([Apêndice],[Appendix]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Material adicional],[Additional material])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  if named{section("acknowledgements",tr([Agradecimentos],[Acknowledgments]))}
  section("ai-use",tr([Declaração sobre o uso de IA generativa e tecnologias assistidas por IA no processo de redação],[Declaration of generative AI and AI-assisted technologies in the writing process]))
  refs()
  if mode=="complete"{
    pagebreak(weak:true);metadata(include-code:false,include-ack:false)
    if extended-filled{pagebreak(weak:true);extended()}
  }else{
    if (named and ("correspondence","funding","author-contributions","conflicts","data-availability","ethics").any(k=>has(s(k)))) or ("anonymous-conflicts","anonymous-data-availability","anonymous-ethics","open-science").any(k=>has(s(k))){
      block(text(style:"italic",tr([As declarações estão na exportação Informações de submissão.],[Declarations are in the Submission information export.])))
    }
    if extended-filled{block(text(style:"italic",tr([O resumo expandido está na exportação Resumo expandido.],[The Portuguese extended abstract is in the Extended abstract export.])))}
  }
}
