#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:10mm,bottom:15mm,left:20mm,right:20mm),footer-descent:0pt,footer:context{
    set text(size:10pt)
    set par(leading:2pt,spacing:2pt)
    align(right,[TransInformação | Campinas])
    align(right,text(size:11pt,str(counter(page).get().first())))
  })
  set text(font:("Arial",)+latin-sans,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:7.9pt,spacing:7.9pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:19pt,below:8pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:19pt,below:8pt,sticky:true,align(center,h.body))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular")
  show quote.where(block:true):q=>block(width:100%,inset:(left:40mm),above:12pt,below:12pt,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:("Moniker Basic Light",)+latin-sans,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[ – ])
  show:oni-figures.with(layout:p=>{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[ – ]}else{[]})+if p.title!=none{p.title}else{[]}
    if has(cap){block(width:100%,above:6pt,below:4pt,sticky:true,align(center,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(center,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:9pt)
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
  let title(code)={
    let t=if lang==code{meta.title}else{g("title_"+code)}
    if has(t){
      block(width:100%,below:8pt,sticky:true,if code=="en"{emph(t)}else{strong(t)})
    }
  }
  let order-word(w)={
    let key=lower(w)
    for (pattern,repl) in (("[áàâãä]","a"),("[éèêë]","e"),("[íìîï]","i"),("[óòôõö]","o"),("[úùûü]","u"),("ç","c"),("ñ","n")){key=key.replace(regex(pattern),repl)}
    key
  }
  let abstract(code)={
    let a=if lang==code{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let words=if lang==code{meta.keywords_list}else if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}
    let k=words.filter(w=>w!="").sorted(key:order-word).join(". ")
    set text(lang:code,style:if code=="en"{"italic"}else{"normal"})
    set par(first-line-indent:0pt)
    if has(a){heading(numbering:none,if code=="pt"{[Resumo]}else{[Abstract]});a;parbreak()}
    if has(k){block(width:100%,above:8pt)[#strong(if code=="pt"{[Palavras-chave:]}else{[Keywords:]}) #k.]}
  }
  let cover()={
    title("pt")
    title("en")
    field(tr([Categoria do artigo:],[Article category:],[Categoría del artículo:]),g("article_type"))
    field(tr([Título abreviado:],[Running title:],[Título abreviado:]),g("running_title"))
    if named{
      people()
      set text(size:10pt)
      field([Artigo derivado de dissertação ou tese:],s("thesis-origin"))
      field([Conflict of interest:],s("conflicts"))
      field([Support:],s("funding"))
      field([Parecer do Comitê de ética:],s("ethics"))
      section("author-contributions",[Colaboradores])
      section("acknowledgements",[Agradecimentos])
    }else{
      field([Conflict of interest:],s("anonymous-conflicts"))
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:0pt)
  }
  let record(f,external:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind:f.kind,n:n,external:external,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<tinf-art>])
    if mode in ("main","complete") and not external{
      block(width:100%,above:8pt,below:8pt,align(center,emph([#f.supplement #numbering(f.numbering,n) — #tr([após as referências.],[after the references.],[después de las referencias.])])))
    }
  }
  let capture(c,external:false)={
    show figure.where(kind:image):f=>record(f,external:external)
    show figure.where(kind:table):f=>record(f,external:external)
    show table:t=>context{
      pdf.artifact([#metadata((kind:table,n:none,external:external,numbering:none,supplement:[Tabela],body:t,title:none,translated:none,note:none,footnotes:[]))<tinf-art>])
    }
    c
  }
  let artwork()=context{
    for x in query(<tinf-art>).map(m=>m.value){
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      if x.title!=none{block(width:100%,above:8pt,below:4pt,sticky:true)[#strong[#x.supplement #numbering(x.numbering,x.n) –] #x.title]}
      x.body
      if x.translated!=none{block(above:4pt,x.translated)}
      if x.note!=none{block(above:4pt,x.note)}
      x.footnotes
    }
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
  let letter()={
    title("pt")
    title("en")
    if named{
      people()
      section("cover-letter",[Carta de apresentação])
      section("reviewer-suggestions",[Indicação de revisores])
      section("submission-declarations",[Declarações])
      if has(s("submission-declarations")){for a in authors{v(18pt);line(length:65mm);block(a.name)}}
    }
  }
  let supplementary(with-refs:true)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  if mode=="title"{cover();return}
  if mode=="letter"{letter();return}
  if mode=="supplement"{supplementary();return}
  if mode=="artwork"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<tinf-suppressed-note>).any(m=>m.value==e.note.location()){e}}
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<tinf-suppressed-note>])}
      capture(s("body"),external:true)
      capture(s("figures"),external:true)
      capture(s("tables"),external:true)
    }
    artwork()
    return
  }
  cover()
  if named and has(s("body")){pagebreak(weak:true)}
  abstract("pt")
  abstract("en")
  let ethics=s(if named{"ethics"}else{"anonymous-ethics"})
  let content=s("body")
  if has(content){
    let pieces=content.at("children",default:(content,))
    let index=pieces.position(h=>h.func()==heading and lower(number-text(h.body)) in ("procedimentos metodológicos","métodos","método","metodologia","methods","methodology"))
    let stop=if index!=none{range(index+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth<=pieces.at(index).depth)}else{none}
    let cut=if stop==none{pieces.len()}else{stop}
    capture(pieces.slice(0,cut).join())
    if has(ethics){field(tr([Procedimentos éticos:],[Ethical procedures:],[Procedimientos éticos:]),ethics)}
    capture(pieces.slice(cut).join())
  }else if has(ethics){field(tr([Procedimentos éticos:],[Ethical procedures:],[Procedimientos éticos:]),ethics)}
  section("conclusions",tr([Considerações Finais],[Final considerations],[Consideraciones finales]))
  context{if query(<tinf-art>).len()>0{block(emph(tr([As ilustrações e tabelas são apresentadas após as referências.],[Figures and tables appear after the references.],[Las figuras y tablas aparecen después de las referencias.]))) }}
  refs()
  capture(s("figures"),external:true)
  capture(s("tables"),external:true)
  artwork()
  if mode=="complete"{supplementary(with-refs:false);if named and has(s("cover-letter")){pagebreak(weak:true);letter()}}
  else if has(s("appendix")) or has(s("supplementary-material")){block(emph(tr([Os apêndices e o material suplementar estão na exportação Material suplementar.],[Appendices and supplementary material are in the Supplement export.],[Los apéndices y el material complementario están en la exportación Material complementario.])))}
  if mode=="main" and named and ("cover-letter","reviewer-suggestions","submission-declarations").any(k=>has(s(k))){block(emph(tr([A carta e as declarações de submissão estão na exportação Carta.],[The submission letter and declarations are in the Letter export.],[La carta y las declaraciones están en la exportación Carta.])))}
}
