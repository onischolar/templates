#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[])
  let mode = g("output")
  let cover=mode=="title-page" or mode=="preview" and not meta.is_blind
  let paper=mode!="title-page"
  let people=if not meta.is_blind{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  let blue=rgb("#32618e")
  let quiet=rgb("#5a6472")
  let ink=rgb("#222222")
  let sans=("Noto Sans",)+latin-sans
  let article=g("article_type")
  let running=g("running_title")
  let row(c,size:10pt,font:("Noto Serif",)+latin-serif,fill:black,lead:6.35pt,a:left,above:3pt,below:3pt,keep:false)=block(width:100%,above:above,below:below,sticky:keep,{
    set text(size:size,font:font,fill:fill)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(a,c)
  })
  let section(c)=row(strong(c),size:12.5pt,font:sans,fill:blue,lead:3.85pt,above:11pt,below:8pt,keep:true)
  let tier(c,i)=if i==1{section(c)}else{
    row(if i==2{strong(c)}else{emph(strong(c))},size:if i==2{10.5pt}else{10pt},font:sans,fill:ink,above:7pt,below:7pt,keep:true)
  }
  let line-head(c)=block(width:100%,fill:blue,inset:(x:4pt,y:1.25pt),above:0pt,below:9.83pt,sticky:true,{
    set text(size:8.5pt,font:sans,fill:white,weight:"bold")
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    c
  })
  let folio(c)=align(center,text(font:sans,size:8pt,fill:quiet)[Page #c])
  let framed(doc,is-cover)={
    let section-origin=label(if is-cover{"jecs-title-start"}else{"jecs-manuscript-start"})
    page(paper:"a4",margin:25mm,header-ascent:29.37pt,footer-descent:35.58pt,header:context{
      let first=here().page()==locate(section-origin).page()
      set text(font:sans,size:8pt,fill:quiet,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:2.9pt,spacing:2.9pt,justify:false)
      if first{
        v(53.3pt)
        grid(columns:(1fr,150pt),align:(left+top,right+top),
          [#text(size:13pt,fill:blue,strong([Journal of Ethnic and Cultural Studies (JECS)]))#linebreak()#if is-cover{[Title page – not sent to reviewers]}else if meta.is_blind{[Blinded manuscript]}else{[Manuscript]}],
          [
            #if present(g("manuscript_id")){[#strong([Manuscript ID:]) #g("manuscript_id")#linebreak()]}
            #if present(g("submission_date")){[Submission date: #g("submission_date")#linebreak()]}
            #if not is-cover and present(g("word_count")){[Word count: #g("word_count")#linebreak()]}
            ejecs.org/index.php/JECS
          ])
        v(7pt)
        
      }else{
        grid(columns:(1fr,1fr),align:(left+top,right+top),
          emph(if is-cover{[JECS – Title Page]}else if meta.is_blind{[JECS – Blinded manuscript]}else{[JECS – Manuscript]}),
          emph(running))
        line(length:100%,stroke:.35pt+quiet)
      }
    },footer:context{
      folio(str(counter(page).get().first()))
    },{[#metadata(none)#section-origin];place(top+left,dy:19.13pt,grid(columns:36*(1fr,),gutter:0pt,..range(36).map(i=>rect(width:100%,height:4.45pt,stroke:none,fill:(blue,rgb("#cf3733"),rgb("#e8aa44"),rgb("#4ca8b7"),rgb("#4e9a4a"),white).at(calc.rem(i,6))))));doc})
  }
  let units=people.map(a=>a.affiliation_list.map(u=>if present(u.at("name_en",default:"")){u.name_en}else{u.name})).flatten().filter(present).dedup()
  let idx(a)=a.affiliation_list.map(u=>if present(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(present).dedup().map(u=>str(units.position(v=>v==u)+1)).join(",")
  let per(k,name,default:"")={
    let r=g(k).split("\n").map(v=>v.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).find(v=>v.len()==2 and v.first()==name)
    if r==none{default}else{r.last()}
  }
  let orcid(a)=per("author_orcids",a.name,default:a.at("orcid",default:""))
  let contact=g("corresponding_author")
  let removed=[Removed for peer review; see the separate title page.]
  let declarations(is-cover)={
    section([Declarations])
    for (label,val) in (
      ([Author Contributions:],if is-cover{g("contribution")}else{removed}),
      ([Funding:],if is-cover{g("funding")}else{removed}),
      ([Ethics Statement:],if is-cover{g("ethics")}else{g("ethics_blind")}),
      ([Positionality Statement:],if is-cover{g("positionality")}else{g("positionality_blind")}),
      ([Declaration of Interest:],if is-cover{g("interests")}else{g("interests_blind")}),
      ([Data Availability:],if is-cover{g("data_availability")}else{g("data_blind")}),
      ([Acknowledgements:],if is-cover{s("acknowledgements")}else{removed}),
    ){
      if present(val){row([#strong(label) #val],size:9.5pt,lead:3.5pt,above:2pt,below:2pt)}
    }
    if present(g("ai_disclosure")){
      section([AI Disclosure Statement])
      row(g("ai_disclosure"),size:9.5pt,lead:3.5pt)
    }
  }
  let objects(c)={
    set figure(gap:5pt)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):it=>context {
      let gap=text.size+par.leading
      if it.placement==none {block(above:gap,below:gap,it)}
      else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
    }
    show figure.where(kind:table):set block(breakable:true)
    show figure.where(kind:table):set align(left)
    show figure.where(kind:image):set align(left)
    show figure.caption:x=>block(width:100%,sticky:x.kind==table,{
      set text(font:sans,size:9.5pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      align(left,[#strong([#x.supplement #x.counter.display(x.numbering).]) #emph(x.body)])
    })
    set table(align:left+top,stroke:(x,y)=>if y==0{(top:.45pt,bottom:.45pt)}else{none},inset:3.2pt)
    show table.cell:set text(size:8.5pt,font:sans)
    show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    show quote.where(block:true):q=>block(width:100%,inset:(left:28.35pt,right:18pt),above:8pt,below:8pt,q.body)
    show footnote.entry:set text(size:8pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    c
  }
  set text(font:("Noto Serif",)+latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6.35pt,spacing:12.35pt,justify:true)
  if mode=="title-page" and meta.is_blind {framed(row(strong(meta.title),size:14pt,font:sans),true);return}
  if cover{
    framed({
      v(42pt)
      line-head([TITLE PAGE])
      row(strong(meta.title),size:14pt,font:sans,fill:rgb("#111111"),above:0pt,below:8pt,keep:true)
      if people.len()>0{
        row(people.map(a=>{
          let mark=if a.name==contact{"*"}else{""}
          let at=idx(a)+mark
          [#strong(a.name)#if present(at){super(at)}]
        }).join([, ]),size:10.5pt,font:sans,below:4pt,keep:true)
      }
      for (i,u) in units.enumerate(){
        let os=people.filter(a=>a.affiliation_list.any(v=>v.name==u or v.at("name_en",default:"")==u)).map(orcid).filter(present).dedup()
        row([#super(str(i+1)) #u#if os.len()>0{[ • ORCID: #os.join("; ")]}],size:7.5pt,font:sans,lead:3.2pt,above:0pt,below:0pt)
      }
      if present(contact){
        row(emph([Corresponding author: #contact#if present(g("correspondence_email")){[ • Email: #g("correspondence_email")]}]),size:7.5pt,font:sans,fill:ink,above:4pt,below:9pt)
      }
      section([Manuscript Information])
      let ids=people.map(a=>if present(orcid(a)){[ #a.name: #orcid(a) ]}else{[]}).filter(present)
      table(columns:(160pt,1fr),align:left+top,stroke:.45pt+rgb("#b9c6d2"),inset:(x:5pt,y:4.5pt),
        ..(
          ([Article type],article),([Short running title],running),
          ([Word count],g("word_count")),([Number of tables / figures],g("objects_count")),
          ([Corresponding author],{if present(contact){[ #contact ]};if present(g("postal_address")){[ #g("postal_address") ]};if present(g("telephone")){[ #g("telephone") ]};if present(g("correspondence_email")){[ #g("correspondence_email") ]}}),
          ([ORCID],ids.join(linebreak())),
        ).map(((label,value))=>(
          text(size:8.5pt,font:sans,strong(label)),text(size:8.5pt,font:sans,value)
        )).flatten())
      declarations(not meta.is_blind)
      if present(s("biography")){
        section([Notes on Contributors])
        s("biography")
      }
      section([Author Statements])
      for assertion in (
        [The work is unpublished, original and not being considered by another journal.],
        [Every author has approved the manuscript and its submission to JECS.],
        [Permission is in place for any third-party copyrighted content.],
        [All authors consent to publication under CC BY 4.0 if the manuscript is accepted.],
      ){
        row(grid(columns:(13pt,1fr),align:left+top,rect(width:7pt,height:7pt,stroke:.55pt),assertion),size:9.5pt,above:3pt,below:3pt)
      }
      row([Corresponding author’s signature: #line(length:112pt,stroke:.4pt) #h(7pt) Date: #line(length:77pt,stroke:.4pt)],size:9.5pt)
    },true)
  }
  if paper{
    framed({
      v(42pt)
      line-head([ARTICLE TYPE: #upper(article)])
      row(strong(meta.title),size:14pt,font:sans,fill:rgb("#111111"),above:0pt,below:12pt,keep:true)
      if not meta.is_blind and mode=="manuscript" and people.len()>0 {row(people.map(a=>a.name).join(", "),font:sans);for u in units{row(u,font:sans)}}
      if present(s("abstract")){
        row(strong([ABSTRACT]),size:10pt,font:sans,fill:blue,above:3pt,below:3pt,keep:true)
        row(s("abstract"),size:9pt,lead:3.85pt,above:2pt,below:2pt)
      }
      if meta.keywords_list.len()>0{
        row([#strong([Keywords:]) #meta.keywords_list.join("; ")],size:9pt,lead:3.85pt,above:3pt,below:10pt)
      }
      set heading(numbering:"1.1.1.")
      show heading:h=>context{
        let n=numbering(h.numbering,..counter(heading).at(h.location()))
        tier([#n #h.body],h.depth)
      }
      if present(s("body")){objects(s("body"))}
      declarations(not meta.is_blind)
      if slots.at("bib_entries",default:()).len()>0 or present(s("bibliography")){
        section([References])
        render-bib(s("bibliography"),size:10pt,leading:5pt,hanging-indent:28.35pt,entry-spacing:9pt)
      }
      if present(s("appendix")){
        section([Appendix])
        objects(s("appendix"))
      }
    },false)
  }
}
