#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let short-title()={
    let val=g("short_title",d:meta.title)
    if not has(val){val=meta.title}
    if val.clusters().len() <= 75 {val}else{
      let fit=val.split(" ").fold((text:"",done:false),(a,w)=>{
        let b=if a.text==""{w}else{a.text+" "+w}
        if a.done{a}else if b.clusters().len() <= 72 {(text:b,done:false)}else{(text:a.text,done:true)}
      }).text
      if fit==""{val.clusters().slice(0,72).join("")+"…"}else{fit+"…"}
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center,
    header:context{if counter(page).get().first()>1{pdf.artifact(align(center,text(size:9pt,short-title())))}})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:11pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:4pt,align:left+top,stroke:(x:none,y:.45pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()={
    block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",top-edge:1em,meta.title))
    pair([Article type],g("article_type"))
    pair([Running title],g("short_title"))
    pair([Word count],g("word_count"))
    pair([Figures],g("figure_count"))
    pair([Tables],g("table_count"))
    pair([Supporting material],g("supporting_files"))
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}#if a.at("present_address",default:"")!=""{footnote([Present address: #a.present_address])}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in authors{
        if has(a.at("email",default:"")){pair(if a in ca{[Corresponding author]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      if has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
      s("author-note")
    }

  }
  let declarations()={
    if named{field([Funding],s("funding"))}
    for (k,l) in (("author-contributions",[Author contributions]),("data-availability",[Data availability]),("competing-interests",[Competing interests]),("ethics",[Ethics approval]),("consent",[Consent]),("permission",[Permission]),("trial-registration",[Trial registration]),("ai-declaration",[AI declaration])){field(l,safe(k))}
  }
  let has-declarations()=has(s("funding")) or ("author-contributions","data-availability","competing-interests","ethics","consent","permission","trial-registration","ai-declaration").any(k=>has(safe(k)))
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,[Appendix #letter. #h.body])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading[Additional material]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<form-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[#item.supplement #item.n is supplied separately.])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<form-art>])
      if not source-only{block[Uncaptioned table is supplied separately.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<form-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<form-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables","captions") or not query(<form-source-note>).any(m=>m.value==e.note.location())){e}
  let table-body(content)=context{
    let start=here()
    counter("form-local-note").update(0)
    {
      show footnote:f=>{
        counter("form-local-note").step()
        context{
          let k=numbering("a",counter("form-local-note").get().first())
          [#super(k)#metadata((mark:k,loc:f.location(),body:f.body))<form-table-note>]
        }
      }
      content
    }
    context{for m in query(selector(<form-table-note>).after(start).before(here())){block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let export-art(kind:none,legends:false)=context{
    let items=query(<form-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends and p.kind==table and has(p.title){block(width:100%,sticky:true,[#strong([#p.supplement #p.n.]) #p.title])}
      if not legends{if p.kind==table{table-body(p.body)}else{align(center,p.body)}}
      if (legends or p.kind==image) and has(p.title){block(width:100%,above:5pt,[#strong([#p.supplement #p.n.]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      if not legends and p.kind!=table{p.footnotes}
    }
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(body(),source-only:true)
    export-art(kind:if mode=="figures"{image}else if mode=="tables"{table}else{none},legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="title"{title();return}
  if mode=="declarations"{title();heading(numbering:none)[Ethical and Legal Declarations];declarations();return}
  if mode=="supplement"{field([Supporting information],s("supplementary"));refs();return}
  title()
  field([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  if mode=="main"{capture(body())}else{body()}
  if mode=="complete"{if has-declarations(){heading(numbering:none)[Ethical and Legal Declarations];declarations()}}else if has-declarations(){block[Ethical and legal declarations are supplied in a separate file.]}
  refs()
  if mode=="main"{context{if query(<form-art>).len()>0{heading(numbering:none)[Figure and table legends];export-art(legends:true)}}}
  field([Additional figure legends],s("figure-legends"))
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);field([Supporting information],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supporting information is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
