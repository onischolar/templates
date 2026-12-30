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
  let size=12pt
  let lead=8.7pt
  let es=g("lang",d:"es-ES").starts-with("es")
  let L(a,b)=if es{a}else{b}
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:("Calibri","Carlito")+latin-sans,size:size,top-edge:1em,bottom-edge:0pt,lang:if es{"es"}else{"en"})
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:3): h=>block(sticky:true,underline(h.body))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:L([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:L([Figura],[Figure]))
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:f=>context{if not query(<reed-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<reed-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbol(n)={let syms=("*","†","‡","§","||","¶");syms.at(calc.rem(n - 1,syms.len()))*(calc.floor((n - 1)/syms.len())+1)}
  let table-body(body)=context{
    let start=here()
    counter("reed-table-note").update(0)
    {
      show footnote:f=>{
        counter("reed-table-note").step()
        context{
          let mark=symbol(counter("reed-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<reed-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<reed-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:size,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    let equal=au.filter(a=>a.at("equal_contribution",default:false))
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if equal.len()>0 and a==equal.first(){footnote(numbering:"*",[#equal.map(a=>a.name).join(", ") #L([contribuyeron por igual.],[contributed equally.]) #g("author_equal")])}else if a.at("equal_contribution",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    if equal.len()==0 and has(g("author_equal")){block([#strong(L([Coautoría:],[Equal authorship:])) #g("author_equal")])}
    for a in au{
      for (label,v) in ((L([Correo electrónico],[Email]),a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),(L([Dirección actual],[Present address]),a.at("present_address",default:"")),(L([Dirección],[Address]),a.at("address",default:"")),(L([Nota del autor],[Author note]),a.at("note",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
  }
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let safe(k)=if named{k}else{k+"-blind"}
  let titlepage()={
    title();identity()
    field(L([Tipo de artículo],[Article type]),"article_type")
    field(L([Título abreviado],[Running title]),"short_title")
    if named{
      for (label,k) in ((L([Dirección de correspondencia],[Correspondence address]),"correspondence_address"),(L([Teléfono],[Telephone]),"correspondence_phone")){field(label,k)}
      for a in au.filter(a=>a.at("corresponding",default:false)){block([#strong(L([Autor de correspondencia:],[Corresponding author:])) #a.name])}
    }
    if meta.keywords_list.len()>0{block([#strong(L([Palabras clave:],[Keywords:])) #meta.keywords_list.join("; ")])}
    sec(L([Abreviaturas],[Abbreviations]),"abbreviations")
    sec(L([Conflicto de intereses],[Conflicts of interest]),safe("competing-interests"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,L([Bibliografía],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:L([Apéndice],[Appendix]))
    show heading.where(level:1):h=>context{
      block(width:100%,sticky:true,[#L([Apéndice],[Appendix]) #counter(heading).display("A"). #h.body])
    }
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    let section(items,n)={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:j=>numbering("A.1",n,j))
      set math.equation(numbering:j=>[(#numbering("A.1",n,j))])
      items.join()
    }
    if starts.len()==0{section(parts,1)}
    else{
      if starts.first()>0{section(parts.slice(0,starts.first()),1)}
      for (i,k) in starts.enumerate(){
        section(parts.slice(k,starts.at(i+1,default:parts.len())),i+1)
      }
    }
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<reed-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{L([Tabla #n al final del manuscrito],[Table #n at end of manuscript])}else{L([Figura #n en archivo separado],[Figure #n supplied separately])}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<reed-art>])
      if visible{block(width:100%,align(center,L([Tabla al final del manuscrito],[Table at end of manuscript])))}
    }
    if not visible{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<reed-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<reed-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,[#strong[#if kind==table{L([Tabla],[Table])}else{L([Figura],[Figure])} #x.n.] #x.title])}
      if kind==table{if i>0{pagebreak(weak:true)};set par(leading:15.6pt,spacing:15.6pt);cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }

  let body()={
    s("body")
    sec(L([Ética],[Ethics]),safe("ethics-statement"))
    field(L([Registro del ensayo],[Trial registration]),"trial_registration")
  }
  let ga()={
    set figure(numbering:none,supplement:none)
    if has(s("graphical-abstract")){s("graphical-abstract")}
    sec(L([Puntos destacados],[Key points]),"highlights")
  }
  if mode=="graphical-abstract"{ga();return}
  if mode=="lay-summary"{sec(L([Resumen profano],[Lay summary]),"lay-summary");return}
  if mode=="supplement"{title();identity();sec(L([Material suplementario],[Supplementary material]),"supplement");return}
  if mode in ("figures","tables"){
    set heading(bookmarked:false,outlined:false)
    show footnote.entry:none
    set footnote.entry(separator:none)
    capture({body();s("figures");s("tables");appendix()},visible:false)
    if mode=="figures"{replay(image,images:true,captions:false)}else{replay(table)}
    return
  }
  titlepage()
  if has(s("abstract")) or has(s("abstract-en")) or has(s("body")){pagebreak(weak:true)}
  sec(L([Resumen],[Abstract]),"abstract")
  sec([Abstract],"abstract-en")
  if has(s("key-points")){
    heading(numbering:none,L([Cuadro con puntos clave],[Key points]))
    block(width:100%,stroke:.5pt,inset:8pt,breakable:true,s("key-points"))
  }
  sec(L([Declaración de inclusión y diversidad],[Inclusion and diversity]),"inclusion-diversity")
  sec(L([Declaración de uso de IA],[Declaration of AI use]),safe("ai-declaration"))
  capture({body();s("figures");s("tables");appendix()})
  if named{sec(L([Contribuciones de los autores],[Author contributions]),"author-contributions")}
  refs()
  if named{sec(L([Agradecimientos],[Acknowledgements]),"acknowledgements");sec(L([Financiación],[Funding]),"funding")}
  context if query(<reed-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
  context if query(<reed-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(numbering:none,L([Pies de figura],[Figure legends]))
    replay(image,images:false)
    if has(s("figure-legends")){s("figure-legends")}
  }
  if mode=="complete"{
    context if query(<reed-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,images:true,captions:false)}
    if has(s("graphical-abstract")) or has(s("highlights")){pagebreak(weak:true);heading(numbering:none,L([Resumen gráfico],[Visual abstract]));ga()}
    if has(s("lay-summary")){pagebreak(weak:true);sec(L([Resumen profano],[Lay summary]),"lay-summary")}
    if has(s("supplement")){pagebreak(weak:true);sec(L([Material suplementario],[Supplementary material]),"supplement")}
  }else{
    if has(s("graphical-abstract")) or has(s("highlights")){block(L([Resumen gráfico en archivo separado.],[Visual abstract supplied separately.]))}
    if has(s("lay-summary")){block(L([Resumen profano en archivo separado.],[Lay summary supplied separately.]))}
    if has(s("supplement")){block(L([Material suplementario en archivo separado.],[Supplementary material supplied separately.]))}
  }
}
