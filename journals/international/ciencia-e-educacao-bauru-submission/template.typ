#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults.with(continued:("(continua)","(continuação)","(conclusão)"),repeat-caption:true)
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es,..rest)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,left:30mm,right:20mm,bottom:20mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  set par(leading:lead,spacing:lead+4pt,first-line-indent:(amount:12.5mm,all:true),justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:40mm),above:10pt,below:10pt,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:2pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:3pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[ – ])
  show figure.caption:set text(size:10pt)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
    let caption=(if p.number!=none{p.number}else{[]})+(if p.number!=none and p.title!=none{[ – ]}else{[]})+(if p.title!=none{p.title}else{[]})
    let label()=if caption!=[]{block(width:100%,above:6pt,below:4pt,sticky:true,align(left,caption))}
    p.words
    label()
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(left,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    else{block(width:100%,above:4pt,align(left,emph(tr([Informe a fonte dos dados.],[Specify the data source.],[Indique la fuente de los datos.]))))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:3pt,justify:false)
  let section(k,t)=if has(s(k)){heading(t);s(k)}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let title(t,main:false)=if has(t){block(width:100%,above:8pt,below:8pt,sticky:true,align(center,text(font:("Times New Roman",)+latin-serif,size:if main{14pt}else{14pt},weight:"bold",t)))}
  let people()=if named{
    set par(first-line-indent:0pt,leading:2pt,spacing:3pt,justify:false)
    for a in authors{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    let name=g("corresponding_name")
    let email=g("corresponding_email")
    if not has(email) and has(name){
      let found=authors.find(a=>a.name==name)
      if found!=none{email=found.at("email",default:"")}
    }
    if not has(email) and authors.len()==1{email=authors.first().at("email",default:"")}
    if has(email){block([#if has(name){[#name: ]}#email])}
  }
  let ai-abstract=if has(s("ai-use-abstract")){s("ai-use-abstract")}else{s("ai-use")}
  let ai-method=if has(s("ai-use")){s("ai-use")}else{s("ai-use-abstract")}
  let abstract(code,main:false,with-title:true)={
    let t=if main{meta.title}else{g("title_"+code)}
    let ab=if main{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let keys=if main{meta.keywords_list.join("; ")}else if code=="en"{meta.keywords_en_list.join("; ")}else{g("keywords_"+code)}
    if has(t)or has(ab)or has(keys)or (main and has(ai-abstract)){
      set text(lang:code)
      if with-title{title(t,main:main)}
      set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt,justify:true)
      if has(ab)or (main and has(ai-abstract)){
        block(width:100%,above:5pt,below:3pt,sticky:true,strong(if code=="pt"{[Resumo]}else if code=="es"{[Resumen]}else{[Abstract]}))
        if has(ab){ab}
        if main and has(ai-abstract){if has(ab){[ ]};ai-abstract}
      }
      if has(keys){block(width:100%,above:5pt,below:7pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #keys]}
    }
  }
  let fronts()={
    abstract(lang,main:true)
    if lang!="en"{abstract("en")}
    for code in ("pt","es").filter(x=>x!=lang){abstract(code)}
    if named{people()}
  }
  let refs()=if has(s("bibliography")){
    heading(tr([Referências],[References],[Referencias bibliográficas]))
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:13.8pt)
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt)
  }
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
    let observed=query(<bh-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bh-inline-art>])}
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

  let appendices()=if has(s("appendix")){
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
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice],[Annexe]))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#tr([Apêndice],[Appendix],[Apéndice],[Annexe]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional],[Matériel supplémentaire])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  let safe(k,t)=section(if named{k}else{"anonymous-"+k},t)
  let declarations(private:true)={
    if named and private{
      section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría]))
      section("author-responsibility",tr([Responsabilidade dos autores],[Author responsibility],[Responsabilidad de los autores]))
    }
    safe("ethics",tr([Ética],[Ethics],[Ética]))
    safe("data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
    safe("conflicts",tr([Conflitos de interesse],[Competing interests],[Conflictos de intereses]))
    section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  }
  let title-sheet()={
    title(meta.title,main:true)
    if lang!="en"{title(g("title_en"))}
    if named{people()}
  }
  let cover(include-funding:true)={
    heading(tr([Carta de apresentação],[Cover letter],[Carta de presentación]))
    title(meta.title,main:true)
    if named{people();section("cover-letter",tr([Carta],[Letter],[Carta]))}
    declarations()
    if named and include-funding{section("funding",tr([Financiamento],[Funding],[Financiación]))}
  }
  let method-label=tr([Métodos],[Methods],[Métodos])
  let method-extra()=if has(ai-method){block(width:100%)[#strong(tr([Uso de IA:],[AI use:],[Uso de IA:])) #ai-method]}
  let with-method-add(c,extra,enabled)={
    if not enabled{return c}
    let plain(v)=if v.func()==text{v.text}else if v.has("children"){v.children.map(plain).join("")}else if v.has("body"){plain(v.body)}else{""}
    let match-methods(v)=lower(plain(v)) in ("methods","method","methodology","materials and methods","material and methods","methodological procedures","metodologia","método","métodos","materiais e métodos","material e métodos","procedimentos metodológicos","metodología","materiales y métodos","procedimientos metodológicos")
    let done=false
    let out=[]
    for it in c.at("children",default:(c,)){
      out+=it
      if not done and it.func()==heading and match-methods(it.body){
        out+=parbreak()+extra()+parbreak()
        done=true
      }
    }
    if not done{out+=heading(numbering:none,method-label)+parbreak()+extra()+parbreak()}
    out
  }
  if mode=="title"{title-sheet();return}
  if mode=="cover"{cover();return}
  fronts()
  inline-artwork(with-method-add(s("body"),method-extra,has(ai-method)))
  appendices()
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){s("funding")}
  }
  if mode=="complete"{
    refs()
    pagebreak(weak:true)
    cover(include-funding:false)
  }else{
    if (named and ("author-contributions","author-responsibility","cover-letter","ethics","data-availability","conflicts").any(k=>has(s(k)))) or ("anonymous-ethics","anonymous-data-availability","anonymous-conflicts","open-science").any(k=>has(s(k))){
      block(emph(tr([As declarações de submissão estão na exportação Carta de apresentação.],[Submission declarations are in the Cover letter export.],[Las declaraciones de envío están en la exportación Carta de presentación.])))
    }
    refs()
  }
}
