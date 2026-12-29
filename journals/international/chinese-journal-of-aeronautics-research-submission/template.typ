#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if g("revised",d:false){block(width:100%,below:4pt,align(center,[revised manuscript]))}
    if has(meta.title){block(width:100%,below:8pt,align(center,text(weight:"bold",size:16pt,meta.title)))}
    if a.len()>0{
      block(width:100%,below:6pt,align(center,text(size:10.5pt,weight:"bold",a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))))
      for (i,u) in orgs.enumerate(){block(width:100%,align(center,text(size:9pt,style:"italic",[#super(numbering("a",i+1)) #u.name])))}
    }
    contact()
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:if g("double_spacing",d:false){13pt}else if g("review_spacing",d:false){7.25pt}else{5.7pt},spacing:5.7pt,justify:false,first-line-indent:(amount:10pt,all:true))
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"normal")
  show heading.where(level:4):set text(size:9pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption:it=>align(center,it)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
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
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let form()={
    let zh=g("title_language",d:"en")=="zh"
    let tr(en,cn)=if zh{cn}else{en}
    set page(paper:"a4",margin:(top:20mm,bottom:14mm,x:if zh{31.7mm}else{18mm}),numbering:none)
    set text(font:if zh{zh-serif}else{latin-serif},size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
    block(width:100%,below:12pt,align(center,strong(tr([Title page information for Chinese Journal of Aeronautics],[Chinese Journal of Aeronautics 投稿表信息]))))
    block(width:100%,below:8pt,[#strong(tr([Title of manuscript],[题目])): #meta.title])
    block(width:100%,[ #tr([Article type],[稿件类型]): #if g("article_type")=="review"{tr([Review],[综述])}else{tr([Research Article],[研究论文])}])
    if not meta.is_blind{
      let names=g("author_name_components")
      let names=if has(names){names.split(regex("[ \\t]*;[ \\t]*")).map(v=>v.split(regex("[ \\t]*[|][ \\t]*")))}else{()}
      let split-ok=names.len()==a.len() and names.all(v=>v.len()==2)
      let roles=g("author_positions")
      let roles=if has(roles){roles.split(regex("[ \\t]*;[ \\t]*"))}else{()}
      let roles-ok=roles.len()==a.len()
      if a.len()>0{
        let heads=if zh{([姓名],[职务（职称）],[单位],[E-mail])}else{([Family Name],[Given Name],[Title],[Institution],[Email])}
        table(columns:if zh{(1fr,1fr,2fr,1fr)}else{(1fr,1fr,1fr,2fr,1fr)},stroke:.55pt,align:top+left,
          table.header(..heads),
          ..a.enumerate().map(((i,x))=>{
            let name=if zh{(x.name,)}else if split-ok{names.at(i)}else{(table.cell(colspan:2,x.name),)}
            name+(if roles-ok{roles.at(i)}else{x.at("position",default:"")},units(x).map(u=>u.name).join([; ]),x.at("email",default:""))
          }).flatten()
        )
        if has(g("author_name_components")) and not split-ok and not zh{block([Name components: #g("author_name_components")])}
        if has(g("author_positions")) and not roles-ok{block([#tr([Author positions],[作者职称]): #g("author_positions")])}
      }
      heading(numbering:none,tr([Corresponding author],[联系人]))
      contact()
      for (k,label) in (("correspondence_phone",tr([Tel.],[座机])),("correspondence_mobile",tr([Mobile],[手机])),("correspondence_address",tr([Address],[通信地址])),("correspondence_fax",tr([Fax],[传真]))){if has(g(k)){block([#label: #g(k)])}}
      if has(s("research-background")) or has(s("funding")){heading(numbering:none,tr([Research background],[课题背景]));s("research-background");s("funding")}
      if has(s("ai-declaration")) or g("ai_use") in ("yes","no"){
        heading(numbering:none,tr([AI tools use statement],[AI使用声明]))
        if g("ai_use")=="yes"{tr([Yes],[是])}else if g("ai_use")=="no"{tr([No],[否])}
        s("ai-declaration")
      }
      for (k,label) in (("recommended-reviewers",tr([Recommended reviewers],[推荐审稿人])),("opposed-reviewers",tr([Opposed reviewers],[回避审稿人])),("submission-remarks",tr([Remarks],[附言])),("competing-interests",tr([Declaration of competing interest],[利益冲突声明])),("author-contributions",tr([Author contributions],[作者贡献])),("acknowledgements",tr([Acknowledgements],[致谢]))){sec(k,label)}
    }
  }
  if part=="title-page"{
    form()
    return
  }
  if part in ("preview","main"){
    author-front()
    if has(g("abbreviations")){[#footnote([Abbreviations: #g("abbreviations")])]}
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    sec("notation",[Nomenclature])
    s("body")
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("data-availability",[Data availability])
    sec("tables",[Tables])
    sec("figures",[Figures])
    sec(if meta.is_blind or not has(s("ai-declaration")){"ai-declaration-blind"}else{"ai-declaration"},[Declaration of generative AI and AI-assisted technologies])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    bib([References],10pt,if g("double_spacing",d:false){13pt}else{4pt})
    if part=="preview" and not meta.is_blind{sec("author-biographies",[Biographies])}
    render-appendix()
    if part == "main" {
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material is supplied in a separate file.]))
      }
      if has(s("figure-legends")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The figure captions are available in the separate caption file.]))
      }
      if not meta.is_blind and has(s("author-biographies")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [The biographies are supplied in a separate file.]))
      }
    }
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if g("double_spacing",d:false){14.3pt}else if g("review_spacing",d:false){7.98pt}else{4pt})}
  }
  if part=="preview" and has(s("figure-legends")) {
    if part=="preview" {pagebreak(weak:true)}
    sec("figure-legends",[Figure captions])
  }
  if not meta.is_blind and part=="biographies"{sec("author-biographies",[Biographies])}

}
