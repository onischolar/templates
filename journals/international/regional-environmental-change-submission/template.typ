#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let numbered=g("line_numbers",d:true) and mode=="main"
  let unit(a)=a.affiliation_list.map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.name}).filter(has).dedup()
  let contacts=people.filter(a=>a.at("corresponding",default:false))
  let correspond=if contacts.len()>0{contacts.first()}else{people.find(a=>has(a.at("email",default:"")))}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if numbered
  show selector(raw).or(figure,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  set table(inset:4pt,align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let heading-row(c)=heading(numbering:none,c)
  let part(t,k)=if has(s(k)){heading-row(t);s(k)}
  let row(t,v)=if has(v){block([#strong(t) #v])}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let identity()=if named{
    for a in people{
      block([#strong(a.name)#if unit(a).len()>0{[ — #unit(a).join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if a==correspond{[ (Corresponding author)]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}])
    }
    if correspond!=none{row([Correspondence:],(g("correspondence_address"),g("correspondence_phone"),correspond.at("email",default:"")).filter(has).join("; "))}
    if has(s("contact-details")){row([Contact details:],s("contact-details"))}
    if has(s("title-note")){footnote(numbering:n=>"",s("title-note"))}
    if has(s("author-note")){footnote(numbering:n=>"",s("author-note"))}
  }
  let front()={
    row([Article type:],g("article_type",d:"Original Research Article"))
    title();identity()
    part([Abstract],"abstract")
    if meta.keywords_list.len()>0{row([Keywords:],meta.keywords_list.join(" · "))}
    row([Text words:],g("manuscript_words"))
    row([Figures and tables:],g("figure_table_count"))
    row([Weighted word total:],g("weighted_words"))
    pagebreak(weak:true)
  }
  let table-body(body)=context{
    let start=here()
    counter("rec-table-note").update(0)
    {
      show footnote:f=>{
        counter("rec-table-note").step()
        context{
          let mark=numbering("a",counter("rec-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<rec-table-note>]
        }
      }
      body
    }
    context{
      let ns=query(selector(<rec-table-note>).after(start).before(here()))
      for n in ns{block(width:100%,above:4pt,[#super(n.value.mark) #n.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<rec-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<rec-hidden-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let render-app()=if has(s("appendix")){{
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    s("appendix")
  }}
  let source()={s("body");s("tables");s("figures");render-app()}
  let capture(source-body,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let t=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,num:n,supp:f.supplement,body:if p==none{f.body}else{p.body},title:t,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<rec-art>])
        if not source-only{
          block(width:100%,above:6pt,below:6pt,[#strong[#f.supplement #n] #if has(t){t} — supplied separately.])
        }
      }else if not source-only{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,supp:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<rec-art>])
      if not source-only{block([Table supplied separately.])}
    }
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>{pdf.artifact([#metadata(f.location())<rec-hidden-note>]);[]}
      show footnote.entry:none
      pdf.artifact(source-body)
    }else{source-body}
  }
  let separate(kind)=context{
    let items=query(<rec-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if x.num!=none or has(x.title){[#strong[#x.supp #x.num] #if has(x.title){x.title}]}
      if kind==table and has(cap){block(width:100%,below:6pt,sticky:true,cap)}
      if kind==table{table-body(x.body)}else{align(center,x.body)}
      if kind==image and has(cap){block(width:100%,above:6pt,cap)}
      if has(x.translated){block(x.translated)}
      if has(x.note){block(x.note)}
      x.footnotes
    }
  }
  let refs()={
    if has(s("bibliography")){heading-row([References]);render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:8pt,hanging-indent:1.5em)}
    else if has(s("bib_manual")){heading-row([References]);s("bib_manual")}
  }
  let declarations()={
    let fields=(("conflicts",[Disclosure of potential conflicts of interest]),("ethics",[Ethics approval]),("consent",[Consent]),("data-availability",[Data availability]),("author-contributions",[Authors' contributions]))
    let value(k)=s(if named{k}else{k+"-blind"})
    let use=fields.filter(x=>has(value(x.first())))
    if use.len()>0{heading-row([Compliance with Ethical Standards]);for (k,t) in use{row(t,value(k))}}
  }
  if mode in ("figures","tables"){
    capture(source(),source-only:true)
    separate(if mode=="tables"{table}else{image})
  }else if mode=="supplement"{
    title();identity();heading-row([Regional Environmental Change — Electronic supplementary material])
    set figure(numbering:"S1")
    if has(s("supplement")){s("supplement")}
    if has(s("supplementary-information")){s("supplementary-information")}
  }else{
    front()
    counter(footnote).update(0)
    if mode=="main"{capture(source())}else{source()}
    if named{part([Acknowledgments],"acknowledgements");part([Funding],"funding")}
    part([Notes],"notes");part([Table captions],"table-legends");part([Figure captions],"figure-legends")
    declarations()
    refs()
    if has(s("supplement")) or has(s("supplementary-information")){
      if mode=="complete"{part([Electronic supplementary material],"supplement");part([Supplementary information],"supplementary-information")}else{row([Electronic supplementary material:],[Supplied as a separate file.])}
    }
  }
}
