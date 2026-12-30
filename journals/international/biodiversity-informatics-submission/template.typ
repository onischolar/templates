#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let language=meta.lang_code.split("-").first()
  let tr(en,es,pt)=if language=="es"{es}else if language=="pt"{pt}else{en}
  let figlabel=tr([Figure],[Figura],[Figura])
  let tablabel=tr([Table],[Tabla],[Tabela])
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:language,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:1em,leading:1.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:it=>{set text(font:("Libertinus Serif",)+latin-serif);smallcaps(it)}
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:27.6pt,below:27.6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tablabel)
  show figure.where(kind:image):set figure(supplement:figlabel)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set par.line(numbering:none)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:f=>context{if not query(<bi-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("bi-table-note").update(0)
    {
      show footnote:f=>{
        counter("bi-table-note").step()
        context{
          let mark=numbering("a",counter("bi-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<bi-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<bi-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,{set par(leading:lead);[#super(m.value.mark) #m.value.body]})
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:15pt,weight:"bold",meta.title))}
  let identity()=if named and au.len()>0{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let affs=au.map(units).flatten().dedup()
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#text(font:("Libertinus Serif",)+latin-serif,smallcaps(a.name))#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    for a in au{
      for (label,v) in ((tr([Email],[Correo],[E-mail]),a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),(tr([Present address],[Dirección actual],[Endereço atual]),a.at("present_address",default:"")),(tr([Address],[Dirección],[Endereço]),a.at("address",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
  }
  let sec(label,k,required:false)=if required or has(s(k)){heading(numbering:none,label);if has(s(k)){s(k);parbreak()}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Literature Cited],[Literatura citada],[Literatura citada]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apéndice],[Apêndice]))
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[#tr([Appendix],[Apéndice],[Apêndice]) #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let marker(kind,n)=block(width:100%,align(center,[#if kind==table{tablabel}else{figlabel} #if n!=none{n} #tr([at end of manuscript],[al final del manuscrito],[no final do manuscrito])]))
  let capture(content,visible:true)={
    show figure.where(kind:image):set figure(alt:"Figure at end of manuscript")
    show figure.where(kind:table):set figure(alt:"Table at end of manuscript")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<bi-art>])
      if visible{marker(f.kind,n)}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<bi-art>])
      if visible{marker(table,none)}
    }
    content
  }
  let replay(first-break:true)=context{
    let items=query(<bi-art>).map(m=>m.value)
    items=items.filter(x=>x.kind==table)+items.filter(x=>x.kind!=table)
    for (i,x) in items.enumerate(){
      if first-break or i>0{pagebreak(weak:true)}
      set par.line(numbering:none)
      let cap=if has(x.title){block(width:100%,above:6pt,below:6pt,sticky:true,{set par(first-line-indent:0pt,leading:lead,spacing:lead);[#strong[#if x.kind==table{tablabel}else{figlabel} #x.n.] #x.title]})}
      if x.kind==table{cap;table-body(x.body)}else{align(center,x.body);cap}
      if has(x.note){x.note;parbreak()}
      if has(x.translated){x.translated}
      if has(x.footnotes){x.footnotes}
    }
  }
  if mode=="supplement"{title();identity();sec(tr([Supplementary material],[Material suplementario],[Material suplementar]),"supplement");return}
  if mode=="artwork"{
    set heading(bookmarked:false,outlined:false)
    set par.line(numbering:none)
    {
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote):none
      show footnote:none
      pdf.artifact(capture({s("body");appendix();s("figures");s("tables")},visible:false))
    }
    replay(first-break:false);return
  }
  title();identity()
  sec(tr([Abstract],[Resumen],[Resumo]),"abstract")
  if meta.keywords_list.len()>0{block([*#tr([Key words],[Palabras clave],[Palavras-chave]):* #meta.keywords_list.join("; ")])}
  let body-links(content)={
    show footnote:f=>{show link:x=>x;f}
    show link:l=>if type(l.dest)==str and (l.dest.starts-with("http://") or l.dest.starts-with("https://")){
      if l.body==text(l.dest){[URL#footnote(l)]}else{[#l.body#footnote(link(l.dest,l.dest))]}
    }else{l}
    content
  }
  capture({body-links(s("body"));s("figures");s("tables")})
  let safe(k)=if named{k}else{k+"-blind"}
  if named{
    sec(tr([Funding],[Financiación],[Financiamento]),"funding")
    sec(tr([Acknowledgments],[Agradecimientos],[Agradecimentos]),"acknowledgements")
  }
  sec(tr([Competing Interests],[Conflictos de intereses],[Conflitos de interesses]),safe("competing-interests"),required:true)
  if not has(s(safe("competing-interests"))) and g("no_conflict",d:false){tr([The authors have declared that no competing interests exist.],[Los autores han declarado que no existen conflictos de intereses.],[Os autores declararam que não existem conflitos de interesses.]);parbreak()}
  sec(tr([Data availability],[Disponibilidad de datos],[Disponibilidade de dados]),safe("data-availability"))
  if named{sec(tr([Author contributions],[Contribuciones de autoría],[Contribuições dos autores]),"author-contributions")}
  sec(tr([Declaration of AI Use],[Declaración del uso de IA],[Declaração de uso de IA]),safe("ai-declaration"))
  refs()
  capture(appendix())
  replay()
  if mode=="complete"{sec(tr([Supplementary material],[Material suplementario],[Material suplementar]),"supplement")}
  else if has(s("supplement")){block(tr([Supplementary material is supplied separately.],[El material suplementario se presenta por separado.],[O material suplementar é fornecido separadamente.]))}
}
