#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,left:30mm,bottom:20mm,right:20mm),numbering:"1",number-align:right)
  let font=("Times New Roman",)+latin-serif
  set text(font:font,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:40mm),above:12pt,below:12pt,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[. ])
  show:oni-figures.with(layout:p=>{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+if p.title!=none{p.title}else{[]}
    if has(cap){block(width:100%,above:6pt,below:4pt,sticky:true,align(left,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(left,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let field(t,v)=if has(v){block(width:100%)[#strong(t) #v]}
  let people()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)]
      for u in a.affiliation_list{if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    field(tr([Correspondência:],[Correspondence:],[Correspondencia:]),s("correspondence"))
  }
  let title(code,primary:false)={
    let t=if primary{meta.title}else{g("title_"+code)}
    if has(t){block(width:100%,above:6pt,below:8.7pt,sticky:true,align(center,text(weight:"bold",style:if primary{"normal"}else{"italic"},t)))}
  }
  let initial(w)=if w==""{""}else{
    let chars=w.clusters()
    upper(chars.first())+chars.slice(1).join()
  }
  let abstract(code,primary:false)={
    let a=if primary{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let k=(if primary{meta.keywords_list}else if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}).map(initial).filter(w=>w!="").join("; ")
    set text(lang:code)
    set par(first-line-indent:0pt)
    if has(a){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Resumo:]}else if code=="es"{[Resumen:]}else{[Abstract:]}) #a]}
    if has(k){block(width:100%,above:8.7pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #k]}
  }
  let languages=if lang=="pt"{("pt","en","es")}else if lang=="en"{("en","pt","es")}else{("es","en","pt")}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    align(left,render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt))
  }
  let title-page()={
    set page(margin:(top:18mm,bottom:15mm,left:5mm,right:5mm),numbering:none)
    set text(font:("Arial",)+latin-sans,size:10pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    block(width:100%,below:10pt,align(center,text(size:15pt,weight:"bold",[Sociologias | Title Page])))
    let fields=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
    let author-lines=for a in authors{
      let indices=a.affiliation_list.map(u=>fields.position(x=>x==u.name)).filter(x=>x!=none).map(n=>str(n+1))
      let stars=if has(g("corresponding_author")) and a.name==g("corresponding_author"){"*"}else{""}
      block(width:100%)[#a.name#super(indices.join(",")+stars) #if has(a.at("orcid",default:"")){link("https://orcid.org/"+a.orcid)}]
    }
    let institutions=for (i,u) in fields.enumerate(){block(width:100%)[#super(str(i+1))#u]}
    let paired=(label,instruction,value)=>(
      table.cell(fill:rgb("#d9ead3"),align:left+top,[#strong(label) #parbreak() #instruction]),
      table.cell(align:left+top,value)
    )
    table(columns:(1fr,1fr),stroke:0.55pt,inset:5pt,
      ..paired([Dossiê],[Indique o dossiê quando aplicável à submissão.],g("dossier")),
      ..paired([Título do artigo (idioma principal)],[Título com capitalização normal, sem ponto final.],meta.title),
      ..paired([Título do artigo (traduzido)],[Tradução em inglês para originais em português ou espanhol.],g("title_en")),
      ..paired([Autores],[Nomes completos em linhas separadas, com identificação ORCID e números de afiliação.],author-lines),
      ..paired([Afiliações institucionais],[Departamento, instituição, cidade, estado e país; sem repetir uma mesma unidade.],institutions),
      ..paired([Correspondência],[Nome e correio eletrônico do autor correspondente.],combine(g("corresponding_author"),s("correspondence"))),
      ..paired([Fonte de financiamento],[Entidade financiadora e número do auxílio, ou declaração de ausência.],s("funding")),
      ..paired([Conflito de interesses],[Indique a existência ou ausência de conflitos de interesse.],s("conflicts")),
      ..paired([Contribuição dos autores],[Atribua as funções CRediT a cada pessoa autora.],s("author-contributions")),
      ..paired([Aprovação do Comitê de Ética],[Identifique o parecer ou a situação de não aplicabilidade.],s("ethics")),
      ..paired([Disponibilidade de dados],[Indique se houve dados e onde podem ser consultados.],combine(if g("data_status")=="not-specified"{none}else{g("data_status")},s("data-availability"))),
      ..paired([Informações dos autores],[Titulação, área, instituição e correio eletrônico.],s("author-qualifications")),
      ..paired([Uso de tecnologia assistida por inteligência artificial],[Identifique eventual uso de IA, finalidade e declaração de responsabilidade.],s("ai-use"))
    )
  }
  let attribution-declaration()={
    title(lang,primary:true)
    heading(numbering:none,tr([Termo de autoria, responsabilidade e licença],[Authorship responsibility and license agreement],[Declaración de autoría y licencia]))
    s("authorship-declaration")
    field(tr([Autor correspondente:],[Corresponding author:],[Autor de correspondencia:]),g("corresponding_author"))
    s("correspondence")
    if named{for a in authors{v(20pt);line(length:65mm);block(a.name)}}
  }
  let record(f,external:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,external:external,target:f.at("label",default:none),numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<sociologias-art>])
    if mode in ("main","complete") and not external{
      block(width:100%,above:8.7pt,below:8.7pt,align(center,emph([#f.supplement #numbering(f.numbering,n) — #tr([inserir aqui.],[insert here.],[insertar aquí.])])))
    }
  }
  let capture(c,external:false)={
    show figure.where(kind:image):f=>record(f,external:external)
    show figure.where(kind:table):f=>record(f,external:external)
    show table:t=>context{
      pdf.artifact([#metadata((kind:table,n:none,external:external,target:none,numbering:none,supplement:[Tabela],body:t,title:none,translated:none,note:none,footnotes:[]))<sociologias-art>])
    }
    c
  }
  let artwork()=context{
    for x in query(<sociologias-art>).map(m=>m.value){
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if x.title!=none{block(width:100%,above:8pt,below:4pt,sticky:true)[#strong[#x.supplement #numbering(x.numbering,x.n) –] #x.title]}
      x.body
      if x.translated!=none{block(above:4pt,x.translated)}
      if x.note!=none{block(above:4pt,x.note)}
      x.footnotes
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
    let items = query(<sociologias-art>).map(x => x.value).filter(x => x.external)
    let used = ()
    let groups = if not has(c){()}else{c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)}
    let marker(i)=if i.n!=none{block(width:100%,above:8.7pt,below:8.7pt,align(center,[#i.supplement #numbering(i.numbering,i.n) — #tr([inserir aqui.],[insert here.],[insertar aquí.])]))}
    let result = []
    for paragraph in groups {
      result += paragraph + parbreak()
      let targets = references(paragraph)
      if mode in ("main","complete") {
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
    if mode in ("main","complete") { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    result
  }
  let appendix-items(c)=if not has(c){()}else{
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    range(calc.max(cuts.len(),1)).map(i=>{
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      (content:pieces.slice(begin,end).join(),add:cuts.len()==0)
    })
  }
  let appendix()={
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:tr([Apêndice],[Appendix],[Apéndice])))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional])]}
        p.content
      }
    }
  }
  let supplement(with-refs:true)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  if mode=="title"{if named{title-page()};return}
  if mode=="declaration"{if named{attribution-declaration()};return}
  if mode=="supplement"{supplement();return}
  if mode=="artwork"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<soc-suppressed-note>).any(m=>m.value==e.note.location()){e}}
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<soc-suppressed-note>])}
      capture(s("body"),external:true)
      capture(s("figures"),external:true)
      capture(s("tables"),external:true)
    }
    artwork()
    return
  }
  for code in languages{title(code,primary:code==lang)}
  if named{people()}
  for code in languages{abstract(code,primary:code==lang)}
  capture(body-with-markers(s("body")))
  section("conclusions",tr([Considerações finais],[Final considerations],[Consideraciones finales]))
  if named{
    section("acknowledgements",tr([Agradecimentos],[Acknowledgements],[Agradecimientos]))
    section("funding",tr([Financiamento],[Funding],[Financiación]))
    if ("conflicts","author-contributions","ethics","data-availability","author-qualifications","ai-use").any(k=>has(s(k))) or g("data_status",d:"not-specified")!="not-specified"{block(emph(tr([As informações de autoria e declarações estão em Title Page.],[Authorship details and declarations are in the Title Page export.],[Los datos de autoría y declaraciones están en Title Page.])))}
    if has(s("authorship-declaration")){block(emph(tr([O termo assinado está na exportação Declaração.],[The authorship agreement is in the Declaration export.],[El acuerdo de autoría está en la exportación Declaración.])))}
  }else{
    section("anonymous-conflicts",tr([Conflitos de interesse],[Conflict of interest],[Conflictos de interés]))
    section("anonymous-ethics",tr([Ética],[Ethics],[Ética]))
    section("anonymous-data-availability",tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos]))
  }
  refs()
  capture(s("figures"),external:true)
  capture(s("tables"),external:true)
  artwork()
  if mode=="complete" or g("essential_appendix",d:false){supplement(with-refs:false)}
  if mode=="complete" and named{pagebreak(weak:true);title-page();if has(s("authorship-declaration")){pagebreak(weak:true);attribution-declaration()}}
  if mode!="complete" and not g("essential_appendix",d:false) and (has(s("appendix")) or has(s("supplementary-material"))){block(emph(tr([Apêndices e anexos não essenciais são fornecidos na exportação Material suplementar.],[Nonessential appendices are available in the Supplement export.],[Los apéndices no esenciales están en la exportación Material complementario.])))}
}
