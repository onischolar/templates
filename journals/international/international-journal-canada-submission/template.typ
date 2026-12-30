#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let main=mode in ("submission","complete")
  let lead=15.6pt
  let t(en,fr-text)=en
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"CA",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:1):h=>if h.body==[Introduction]{none}else{h}
  show heading.where(level:2):set text(size:12pt,weight:"regular")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:t([Table],[Tableau]))
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(first-line-indent:0pt,justify:false);strong(meta.title)})}
  let identity()=if named{
    let corr=au.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{let with-mail=au.filter(a=>has(a.at("email",default:"")));if with-mail.len()>0{corr=(with-mail.first(),)}}
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      set par(first-line-indent:0pt)
      block(width:100%,below:lead,sticky:true,{
        strong(a.name)
        let fields=(a.at("degrees",default:""),a.at("degree",default:""),a.at("title",default:""),a.at("position",default:"")).filter(has).dedup()
        if fields.len()>0{[; #fields.join("; ")]}
        if units.len()>0{linebreak();units.join("; ")}
        if has(a.at("address",default:"")){linebreak();a.address}
        if has(a.at("present_address",default:"")){linebreak();[#t("Present address","Adresse actuelle"): #a.present_address]}
        if has(a.at("email",default:"")){linebreak();a.email}
        if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
      })
    }
    for a in corr{block([#t("Corresponding author","Auteur correspondant"): #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
    s("author-details");s("author-note")
  }
  let abstract-block()={
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References (checking copy)]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  let source(note)=if has(note){note;parbreak()}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;table-body(p.body);source(p.note);p.footnotes}
    else{p.body;p.captions;source(p.note);p.footnotes}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:t([Appendix],[Annexe]),numbering:(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=4{letter+"."+n.pos().slice(1).map(str).join(".")}else{none})
            show heading.where(level:1): h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,strong([#t("Appendix","Annexe") #letter. #if h.body!=[Appendix] and h.body!=[Annexe]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,t([Appendix],[Annexe]))}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:t("Figure at end of manuscript","Figure en fin de manuscrit"))
    show figure.where(kind:table):set figure(alt:t("Table at end of manuscript","Tableau en fin de manuscrit"))
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,align(center,[\[Insert #lower(if f.kind==table{"table"}else{"figure"}) #n here\]]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:tab,title:none,note:none,translated:none,footnotes:none))<export-art>])
      if not only{block([\[Insert table here\]])}
    }
    if only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay()=context{
    let items=query(<export-art>).map(m=>m.value)
    items=items.filter(x=>x.kind==table)+items.filter(x=>x.kind!=table)
    for (i,x) in items.enumerate(){
      if i>0 or main{pagebreak(weak:true)}
      set footnote.entry(separator:none)
      let cap=if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{t([Table],[Tableau])}else{[Figure]} #x.n.] #x.title])}
      if x.kind==table{cap;table-body(x.body)}else{align(center,x.body);cap}
      source(x.note);x.translated;x.footnotes
    }
  }
  let contents()={s("body");s("tables");s("figures")}
  let statement(k,h)={
    heading(numbering:none,outlined:false,h)
    let v=s(if named{k}else{k+"-blind"})
    if has(v){v}else{[Not applicable]}
    parbreak()
  }
  let acknowledgements()=if named and (has(s("acknowledgements")) or has(s("writing-assistance"))){
    heading(numbering:none,outlined:false)[Acknowledgements]
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("writing-assistance")){s("writing-assistance");parbreak()}
  }
  let title-page()={
    title();identity()
    acknowledgements()
    if named{sec("author-contributions",[Author contributions])}
    heading(numbering:none,outlined:false)[Statements and Declarations]
    statement("ethics",[Ethical considerations])
    statement("consent-participate",[Consent to participate])
    statement("consent-publication",[Consent for publication])
    statement("conflicts",[Declaration of conflicting interest])
    statement("funding",[Funding statement])
    statement("data-availability",[Data availability])
    if named{sec("ai-disclosure",[Declaration of AI use])}else{sec("ai-disclosure-blind",[Declaration of AI use])}
  }
  let cover()=if named{title();identity();sec("cover-letter",[Cover letter]);if has(s("writing-assistance")){sec("writing-assistance",[Writing assistance])}}
  if mode=="title"{title-page();return}
  if mode=="references"{heading(numbering:none,outlined:false)[Reference checking copy];title();refs();return}
  if mode=="cover"{cover();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if mode=="artwork"{set heading(bookmarked:false,outlined:false);set footnote.entry(separator:none);capture({contents();render-appendix()},only:true);replay();return}
  title();identity();abstract-block()
  capture(contents())
  capture(render-appendix())
  if mode=="complete"{
    refs();replay()
    if named{pagebreak(weak:true);title-page();if has(s("cover-letter")) or has(s("writing-assistance")){pagebreak(weak:true);cover()}}
    sec("supplement",[Supplementary material])
  }else{
    if has(s("bib_manual")){block([This journal requires footnote citations without a separate bibliography. Manually entered references remain in the complete and reference checking copies.])}
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}
