#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(x:1cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:2).or(heading.where(level:3)):set text(weight:"regular",style:"normal")
  show heading.where(level:1):set align(left)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:true)
  show heading:set block(width:100%,above:13.8pt,below:3pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(center,[#c.supplement#if n!=none{[ #n. ]}#c.body]))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()={for v in (meta.title,g("title_es")).filter(has).dedup(){block(width:100%,below:13.8pt,sticky:true,align(left,text(size:14pt,weight:"bold",v)))}}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(a.name)
      let units=a.affiliation_list.map(u=>if not es and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
      for v in (units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block(v)}}
      if has(a.at("present_address",default:"")){block([#tr("Present address","Dirección actual"): #a.present_address])}
      if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia"))}
    }
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Author note","Nota de autoría"),"author-note")
  }
  let front()={
    let english=("abstract","abstract-en").filter(available).map(s)
    if english.len()>0{heading(numbering:none)[Abstract];english.join(parbreak())}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")#if not meta.keywords_list.last().ends-with("."){[.]}])}
    let tx=g("translation_language",d:"es")
    let display=if tx=="de"{("Zusammenfassung","Schlüsselwörter")}else if tx=="fr"{("Résumé","Mots-clés")}else if tx=="pt"{("Resumo","Palavras-chave")}else{("Resumen","Palabras clave")}
    let vals=("abstract-"+tx,"abstract-translation").filter(available).map(s)
    if vals.len()>0{heading(numbering:none,display.first());vals.join(parbreak())}
    if has(g("translated_keywords")){block([#display.last(): #g("translated_keywords")#if not g("translated_keywords").ends-with("."){[.]}])}
    if mode=="complete"{for k in ("es","de","fr","pt").filter(l=>l!=tx){if available("abstract-"+k){heading(numbering:none,[Additional translation (#k)]);s("abstract-"+k)}}}
    else{if ("es","de","fr","pt").filter(l=>l!=tx).any(l=>available("abstract-"+l)){block([Additional translations are retained in the complete checking copy.])}}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named and (available("acknowledgements") or available("funding")){heading(numbering:none)[Acknowledgements];s("acknowledgements");if available("funding"){block([Funding: #s("funding")])}}
    if named{sect([Contributions],"author-contributions")}
    sect([Conflicts of interest],safe("conflicts"));sect([Ethics statement],safe("ethics"));sect([Data availability],safe("data-availability"))
  }
  let ai()=sect([Disclosure of generative AI],safe("ai-declaration"))
  let enote(f)=context{
    counter("iberica-endnotes").step()
    context{
      let n=counter("iberica-endnotes").get().first()
      [#metadata((n:n,loc:f.location(),body:f.body))<iberica-endnote>#link(label("iberica-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    let rows=query(<iberica-endnote>).map(m=>m.value)
    if rows.len()>0 or available("notes"){
      heading(numbering:none)[NOTES]
      for e in rows{[#block(width:100%,[#super(str(e.n)) #e.body])#label("iberica-note-"+str(e.n))]}
      s("notes")
    }
  }
  show footnote.entry:e=>context if not query(<iberica-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<iberica-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<iberica-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,note,caption:none)=context{
    let owner=here()
    let tc=counter("iberica-table-notes")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<iberica-table-note>#super(mark)]
        }
      }
      body
    }
    if caption!=none{v(4pt,weak:true);caption}
    if note!=none{block(width:100%,above:3pt,note)}
    context for e in query(<iberica-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show: if mode in ("figures","tables"){x=>x}else{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body,p.note,caption:if p.above{none}else{p.captions})
    p.footnotes
  }else{oni-figure-layout(p)})}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,[REFERENCES])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let flow(body)=if has(body){
    body
    if available(safe("consent")){sect([Informed consent],safe("consent"))}
    if available(safe("ai-methods")){sect([AI use in methods],safe("ai-methods"))}
  }
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")
    
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(f.body).filter(has)
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<iberica-art>])
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<iberica-art>])
    show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    set heading(outlined:false,bookmarked:false)
    set math.equation(alt:"Equation")
    show math.equation:e=>pdf.artifact([])
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<iberica-source-note>])}
    body
  }
  let artwork(kind)=context{
    for (i,x) in query(<iberica-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        let cap=if x.n!=none or has(x.title){block(width:100%,sticky:true,align(center,[Table #if x.n!=none{[ #x.n. ]}#x.title]))}else{none}
        table-body(x.body,x.note,caption:cap)
      }else{
        set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:x.alt)
        oni-figure(x.body,kind:image,caption:x.title)
      }
      if x.translated!=none{block(x.translated)}
      if x.kind!=table and x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  if mode in ("figures","tables"){
    title();capture({s("body");s("figures");s("tables");s("appendix")})
    artwork(if mode=="figures"{image}else{table})
    if mode=="figures"{s("figure-legends")}else{s("table-legends")}
  }

  else if mode=="title"{title();ident()}
  else if mode=="originality"{title();if named{ident();sect([Sworn statement],"originality")}else{block([A signed statement is a named document.])}}
  else if mode=="supplement"{title();heading(numbering:none)[Supporting material];{show footnote:enote;s("supplement")};refs();notes()}
  else{
    title();ident();front()
    {show footnote:enote;main()}
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none)[Supporting material];{show footnote:enote;s("supplement")}}
      if named{sect([Sworn statement],"originality")}
    }else{
      if available("supplement"){block([Supplementary material is supplied separately.])}
      if named and available("originality"){block([The signed statement is supplied separately.])}
    }
    if named{sect([Author bionotes],"author-biography")};ai();refs();notes();if available("appendix"){heading(numbering:none)[Appendix];s("appendix")}
  }
}
