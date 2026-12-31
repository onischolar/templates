#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let lang=meta.lang_code
  let tr(pt,en,es,fr)=if lang=="en"{en}else if lang=="es"{es}else if lang=="fr"{fr}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:16pt,below:9pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,upper(h.body))
  show heading.where(level:3):set text(style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:10mm),above:12pt,below:12pt,{ 
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:2pt)
    q.body
    if q.attribution != none { align(right,[— #q.attribution]) }
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla],[Tableau]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura],[Figure]))
  set figure.caption(position:top,separator:[. ])
  show:oni-figures.with(layout:p=>{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
    if p.number!=none or p.title!=none{
      let caption=(if p.number!=none{p.number}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+(if p.title!=none{p.title}else{[]})
      block(width:100%,above:9pt,below:4pt,sticky:true,align(left,strong(caption)))
    }
    p.body
    if p.translated!=none{block(width:100%,above:4pt,p.translated)}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    else{block(width:100%,above:4pt,emph(tr([Informe a fonte dos dados.],[Specify the data source.],[Indique la fuente de los datos.],[Indiquez la source des données.])))}
    p.footnotes
  })
  let section(k,t)=if has(s(k)){heading(t);s(k)}
  let title(t)=if has(t){block(width:100%,above:10pt,below:10pt,sticky:true,align(center,strong(t)))}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let people()=if named{
    set par(leading:1.8pt,spacing:3pt,justify:false)
    for a in authors{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("email",default:"")){block(a.email)}
    }
  }
  let abstract(code,main:false)={
    let t=if main{meta.title}else{g("title_"+code)}
    let ab=if main{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let keys=if main{meta.keywords_list.join("; ")}else if code=="en"{meta.keywords_en_list.join("; ")}else{g("keywords_"+code)}
    if has(t)or has(ab)or has(keys){
      set text(lang:code)
      title(t)
      if main and named{people()}
      if has(ab){
        block(width:100%,above:8pt,below:3pt,sticky:true,strong(if code=="pt"{[Resumo]}else if code=="es"{[Resumen]}else if code=="fr"{[Résumé]}else{[Abstract]}))
        ab
      }
      if has(keys){block(width:100%,above:8pt,below:9pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else if code=="fr"{[Mots-clés:]}else{[Keywords:]}) #keys]}
    }
  }
  let fronts()={
    abstract(lang,main:true)
    for code in ("pt","en","es").filter(x=>x!=lang){abstract(code)}
  }
  let notes-counter=counter("end-notes-count")
  let capture-note(f)=context{
    notes-counter.step()
    context {
      let n=notes-counter.get().first()
      [#metadata((number:n,body:f.body,location:f.location()))<bg-endnote>#link(label("bg-note-"+str(n)),super(str(n)))]
    }
  }
  set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context{if not query(<bg-endnote>).any(m=>m.value.location==e.note.location()){e}}
  let notes-list()=context{
    let notes=query(<bg-endnote>).map(v=>v.value)
    if notes.len()>0 or has(s("notes")){
      heading(tr([Notas],[Notes],[Notas],[Notes]))
      set text(size:11pt)
      set par(leading:2pt,spacing:5pt)
      for e in notes{
        block(width:100%)[#metadata(none)#label("bg-note-"+str(e.number))#super(str(e.number)) #e.body]
      }
      if has(s("notes")){s("notes")}
    }
  }
  let refs()=if has(s("bibliography")){
    heading(tr([Referências],[References],[Referencias],[Références]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead+6pt)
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
    let observed=query(<bg-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bg-inline-art>])}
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
  let statements(include-private:true)={
    if named and include-private{
      section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría],[Contributions des auteurs]))
      section("funding",tr([Financiamento],[Funding],[Financiación],[Financement]))
      section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))
    }
    safe("ethics",tr([Ética],[Ethics],[Ética],[Éthique]))
    safe("data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[Disponibilité des données]))
    safe("conflicts",tr([Conflitos de interesse],[Competing interests],[Conflictos de interés],[Conflits d’intérêts]))
    section("open-science",tr([Ciência aberta],[Open science],[Ciencia abierta],[Science ouverte]))
    section("ai-use",tr([Uso de IA],[AI use],[Uso de IA],[Utilisation de l’IA]))
  }

  let cover()={
    heading(tr([Carta de apresentação],[Cover letter],[Carta de presentación],[Lettre de présentation]))
    title(meta.title)
    if named{
      people()
      section("author-biographies",tr([Biografias dos autores],[Author biographies],[Biografías de los autores],[Biographies des auteurs]))
    }
    if has(s("abstract")) or has(s("abstract-"+lang)){heading(tr([Resumo],[Abstract],[Resumen],[Résumé]));combine(s("abstract"),s("abstract-"+lang))}
    if named{
      section("cover-letter",tr([Justificativa de pertinência],[Relevance to the journal],[Justificación de pertinencia],[Pertinence pour la revue]))
      section("editor-comments",tr([Comentários à editoria],[Comments to the editor],[Comentarios al editor],[Commentaires à la rédaction]))
      section("editor-response",tr([Resposta à editoria],[Response to the editor],[Respuesta al editor],[Réponse à la rédaction]))
      section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))
      section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de autoría],[Contributions des auteurs]))
      section("funding",tr([Financiamento],[Funding],[Financiación],[Financement]))
    }
  }
  if mode=="cover"{cover();return}
  if mode=="response"{heading(tr([Resposta aos pareceristas],[Response to reviewers],[Respuesta a revisores],[Réponse aux évaluateurs]));s("reviewer-response");return}
  {
    show footnote:capture-note
    fronts()
    inline-artwork(s("body"))
    statements(include-private:false)
    section("replicability",tr([Replicabilidade],[Replicability],[Replicabilidad],[Reproductibilité]))
    appendices()
  }
  if mode=="main"{
    if named and ("author-biographies","cover-letter","editor-comments","editor-response","acknowledgements","author-contributions","funding").any(k=>has(s(k))){
      block(emph(tr([Os dados de autoria, agradecimentos e comentários estão na exportação Carta de apresentação.],[Author details, acknowledgements and editorial comments are in the Cover letter export.],[Los datos de autoría, agradecimientos y comentarios están en la exportación Carta de presentación.],[Les informations d’auteur et les commentaires sont dans la lettre.])))
    }
    if has(s("reviewer-response")){block(emph(tr([A resposta aos pareceristas está na exportação Resposta aos pareceristas.],[The reviewer response is in the Reviewer response export.],[La respuesta a revisores está en la exportación Respuesta a revisores.],[La réponse aux évaluateurs est dans l’exportation correspondante.])))}
  }
  notes-list()
  refs()
  if mode=="complete"{
    pagebreak(weak:true)
    cover()
    if has(s("reviewer-response")){pagebreak(weak:true);heading(tr([Resposta aos pareceristas],[Response to reviewers],[Respuesta a revisores],[Réponse aux évaluateurs]));s("reviewer-response")}
  }
}
