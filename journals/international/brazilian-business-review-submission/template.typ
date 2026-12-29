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
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,left:30mm,bottom:20mm,right:20mm),numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:12.7mm,all:true),justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:8.7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>[#strong(h.body). ]
  show heading.where(level:5):h=>[#strong(emph(h.body)). ]
  show heading.where(level:4).or(heading.where(level:5)):set block(above:0pt,below:0pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabela]))
  set figure.caption(position:top,separator:linebreak())
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:3pt)
  show:oni-figures.with(layout:p=>{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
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
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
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
    let observed=query(<bbr-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bbr-inline-art>])}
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
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title(t)=if has(t){block(width:100%,above:8pt,below:10pt,sticky:true,align(center,strong(t)))}
  let titles()={
    let primary=meta.at("title",default:"")
    title(if en{g("title_pt")}else{primary})
    title(if en{primary}else{g("title_en")})
  }
  let people(mandatory:false)=if named{
    set par(first-line-indent:0pt,justify:false)
    for (i,a) in authors.enumerate(){
      block[#strong(a.name) #text(size:10pt)[(AU#(i+1))]]
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      else if mandatory{block([ORCID: #tr([not provided],[não preenchido])])}
    }
  }
  let declaration(k,t,status,none-text)={
    heading(numbering:none,t)
    if has(s(k)){s(k)}
    else if g(status,d:"unspecified")=="none"{none-text}
    else{tr([Declaration not provided.],[Declaração não preenchida.])}
  }
  let title-page(include-ack:true)={
    title(tr([Title Page],[Folha de rosto]))
    titles()
    if named{
      people(mandatory:true)
      declaration("conflicts",tr([Conflicts of interest],[Conflitos de interesses]),"conflict_status",tr([The authors declare no conflict of interest.],[Os autores declaram não haver conflito de interesses.]))
      heading(numbering:none)[#tr([Authors' contributions (CRediT)],[Contribuições dos autores (CRediT)])]
      if has(s("author-contributions")){s("author-contributions")}
      else{tr([Author contributions have not been provided.],[Contribuições de autoria não preenchidas.])}
      section("funding",tr([Funding],[Financiamento]))
      if include-ack{section("acknowledgements",tr([Acknowledgments],[Agradecimentos]))}
      section("correspondence",tr([Correspondence],[Correspondência]))
    }else{
      section("anonymous-conflicts",tr([Conflicts of interest],[Conflitos de interesses]))
    }
    section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Data availability],[Disponibilidade de dados]))
  }
  let cover()={
    title(tr([Cover Letter],[Carta de apresentação]))
    if has(g("editor")){block(g("editor"))}
    title(meta.title)
    if named{people()}
    if has(g("article_type")){block[#strong(tr([Manuscript type:],[Tipo de manuscrito:])) #g("article_type")]}
    if named{
      section("cover-letter",tr([Letter],[Carta]))
      section("cover-research-problem",tr([Research problem],[Problema de pesquisa]))
      section("cover-findings",tr([Main findings],[Principais resultados]))
      section("cover-implications",tr([Theoretical and practical implications],[Implicações teóricas e práticas]))
      section("cover-fit",tr([Relevance to BBR],[Relevância para a BBR]))
    }
    declaration("ai-use",tr([Artificial intelligence declaration],[Declaração de uso de IA]),"ai_status",tr([No artificial intelligence or AI-assisted technology was used.],[Não foram utilizadas tecnologias de inteligência artificial ou ferramentas assistidas por IA.]))
    section("open-science",tr([Open science statement],[Declaração de ciência aberta]))
  }
  let ethics=if named{s("ethics")}else{s("anonymous-ethics")}
  let ethics-body()={
    if has(ethics){parbreak();ethics}
    if named and has(g("ethics_code")){parbreak();[#strong(tr([Ethics approval:],[Aprovação ética:])) #g("ethics_code")]}
  }
  let body-with-ethics(c)={
    let seq=c.at("children",default:(c,))
    let text-of(v)=if v.func()==text{v.text}else if v.has("children"){v.children.map(text-of).join("")}else{""}
    let methods=false
    let done=false
    let out=[]
    for it in seq{
      if it.func()==heading and it.depth==1{
        if methods and not done{out+=ethics-body()+parbreak();done=true}
        let key=lower(text-of(it.body))
        methods=key=="methodology" or key=="methods" or key=="metodologia" or key=="métodos" or key=="methodological procedures" or key=="procedimentos metodológicos"
      }
      out+=it
    }
    if not done and (has(ethics)or (named and has(g("ethics_code")))){
      if not methods{out+=heading(numbering:none,tr([Ethics],[Ética]))}
      out+=ethics-body()
    }
    out
  }
  let cover-filled=(named and ("cover-letter","cover-research-problem","cover-findings","cover-implications","cover-fit").any(k=>has(s(k)))) or has(s("ai-use")) or has(s("open-science")) or g("ai_status",d:"unspecified")!="unspecified"
  let title-filled=(named and ("conflicts","author-contributions","funding","correspondence","data-availability").any(k=>has(s(k)))) or ("anonymous-conflicts","anonymous-data-availability").any(k=>has(s(k))) or g("conflict_status",d:"unspecified")!="unspecified"
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([References],[Referências]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{cover();return}
  let note-counter=counter("bbr-note")
  let collect-note(it)=context{
    note-counter.step()
    context{
      let i=note-counter.get().first()
      [#pdf.artifact([#metadata((index:i,body:it.body,origin:it.location()))<bbr-note>])#link(label("bbr-note-"+str(i)),super(str(i)))]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context{if not query(<bbr-note>).any(x=>x.value.origin==e.note.location()){e}}
  show footnote:collect-note
  let endnotes()=context{
    let entries=query(<bbr-note>).map(e=>e.value)
    if entries.len()>0{
      heading(numbering:none,tr([Notes],[Notas]))
      for e in entries{
        block(width:100%)[#metadata(none)#label("bbr-note-"+str(e.index))#super(str(e.index)) #e.body]
      }
    }
  }
  titles()
  if named{people()}
  if has(s("abstract")){
    heading(numbering:none,tr([Abstract],[Resumo]))
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:8.7pt)[#strong(tr([Keywords:],[Palavras-chave:])) #meta.keywords_list.join("; ")]}
  if (has(s("abstract"))or meta.keywords_list.len()>0 or has(meta.at("title",default:""))) and (has(s("body"))or has(s("tables"))or has(s("figures"))or has(s("appendix")) or has(ethics)or (named and has(g("ethics_code")))){pagebreak(weak:true)}
  if has(s("body")){inline-artwork(oni-run-in-headings(body-with-ethics(s("body"))))}
  else{
    if has(ethics)or (named and has(g("ethics_code"))){heading(numbering:none,tr([Ethics],[Ética]));ethics-body()}
    inline-artwork([])
  }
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
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Appendix],[Apêndice]))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#tr([Appendix],[Apêndice]) #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[#tr([Additional material],[Material adicional])]}
        pieces.slice(begin,end).join()
      }
    }
  }
  if named{section("acknowledgements",tr([Acknowledgments],[Agradecimentos]))}
  if mode!="complete"{
    if title-filled{block(text(style:"italic",tr([The author information and declarations are in the Title Page export.],[Os dados de autoria e declarações estão na exportação Folha de rosto.])))}
    if cover-filled{block(text(style:"italic",tr([The cover letter and AI declaration are in the Cover Letter export.],[A carta e a declaração de IA estão na exportação Carta de apresentação.])))}
  }
  endnotes()
  refs()
  if mode=="complete"{
    pagebreak(weak:true);title-page(include-ack:false)
    pagebreak(weak:true);cover()
  }
}
