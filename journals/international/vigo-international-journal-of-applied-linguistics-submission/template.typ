#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")})
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:1):set align(left)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:true)
  show heading:set block(width:100%,above:13.8pt,below:3pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(left,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)]))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=block(width:100%,below:13.8pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))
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
    let display=if tx=="de"{("Zusammenfassung","Schlüsselwörter")}else if tx=="fr"{("Résumé","Mots-clés")}else{("Resumen","Palabras clave")}
    let vals=("abstract-"+tx,"abstract-translation").filter(available).map(s)
    if vals.len()>0{heading(numbering:none,display.first());vals.join(parbreak())}
    if has(g("translated_keywords")){block([#display.last(): #g("translated_keywords")#if not g("translated_keywords").ends-with("."){[.]}])}
    if mode=="complete"{for k in ("es","de","fr").filter(l=>l!=tx){if available("abstract-"+k){heading(numbering:none,[Additional translation (#k)]);s("abstract-"+k)}}}
    else{if ("es","de","fr").filter(l=>l!=tx).any(l=>available("abstract-"+l)){block([Additional translations are retained in the complete checking copy.])}}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect([Author contributions],"author-contributions");sect([Funding],"funding")}
    if named and (mode=="complete" or g("submission_stage")=="accepted"){sect([Acknowledgments],"acknowledgements")}
    else if named and available("acknowledgements"){block([Acknowledgments are withheld until acceptance.])}
    sect([Conflicts of interest],safe("conflicts"))
    sect([Ethics statement],safe("ethics"))
    sect([Data availability],safe("data-availability"))
  }
  let ai()=sect([Disclosure of generative AI],safe("ai-declaration"))
  let enote(f)=context{
    counter("vial-endnotes").step()
    context{
      let n=counter("vial-endnotes").get().first()
      [#metadata((n:n,loc:f.location(),body:f.body))<vial-endnote>#link(label("vial-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    let rows=query(<vial-endnote>).map(m=>m.value)
    if rows.len()>0 or available("notes"){
      heading(numbering:none)[Endnotes]
      for e in rows{[#block(width:100%,[#super(str(e.n)) #e.body])#label("vial-note-"+str(e.n))]}
      s("notes")
    }
  }
  show footnote.entry:e=>context if not query(<vial-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<vial-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body,note)=context{
    let owner=here()
    let tc=counter("vial-table-notes")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<vial-table-note>#super(mark)]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:3pt,note)}
    context for e in query(<vial-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body,p.note)
    if not p.above{v(4pt,weak:true);p.captions}
    p.footnotes
  }else{oni-figure-layout(p)})
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,[References])
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let data-links()={
    let u=g("statistical_output_url")
    let v=g("analysis_data_url")
    for (l,a) in (([Full statistical outputs],u),([Full data analysis file],v)){
      if has(a){block([#l: #if a.starts-with("https://") or a.starts-with("http://"){link(a,a)}else{a}])}
    }
    s("data-analysis-links")
  }
  let flow(body)=if has(body){
    let details={if available(safe("consent")){block([Informed consent: #s(safe("consent"))])};if available(safe("ai-methods")){block([AI use in methods: #s(safe("ai-methods"))])}}
    let has-links=has(g("statistical_output_url")) or has(g("analysis_data_url")) or available("data-analysis-links")
    let parts=body.at("children",default:(body,))
    let d=parts.position(x=>x.func()==heading and lower(number-text(x.body)).contains("data analysis"))
    let m=parts.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
    let ends=if m==none{()}else{range(m+1,parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth<=parts.at(m).depth)}
    let next=ends.at(0,default:none)
    if not has-links{body;details}
    else if d!=none{parts.slice(0,d+1).join();data-links();parts.slice(d+1).join();details}
    else if m!=none{
      let stop=if next==none{parts.len()}else{next}
      parts.slice(0,stop).join();heading(depth:parts.at(m).depth+1)[Data analysis];data-links();details;parts.slice(stop).join()
    }
    else{body;heading[Data analysis];data-links();details}
  }else{
    if has(g("statistical_output_url")) or has(g("analysis_data_url")) or available("data-analysis-links"){heading[Data analysis];data-links()}
    if available(safe("consent")){sect([Informed consent],safe("consent"))}
    if available(safe("ai-methods")){sect([AI use in methods],safe("ai-methods"))}
  }
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")
    if available("appendix"){heading(numbering:none,tr("Appendix","Anexo"));s("appendix")}
  }
  if mode=="title"{title();ident()}
  else if mode=="supplement"{title();heading(numbering:none)[Supporting material];{show footnote:enote;s("supplement")};notes();refs()}
  else{
    title();ident();front()
    {show footnote:enote;main()}
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none)[Supporting material];{show footnote:enote;s("supplement")}}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado."))}
    }
    notes();ai();refs()
  }
}
