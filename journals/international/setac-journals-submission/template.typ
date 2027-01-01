#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let mode=m("document_mode",default:"anonymous-main")
  let blind=meta.is_blind
  let people=if blind{()}else{m("authors",default:())}
  let safe(k)=s(if blind{k+"-blind"}else{k})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let affiliation(a)=if units(a).len()>0{units(a)}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  let orgs=people.map(affiliation).flatten().dedup()
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:11.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let safe-sec(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k)}
  let title()=if has(m("title")){block(width:100%,below:12pt,sticky:true,{
    set text(size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt)
    set par(leading:7pt,first-line-indent:0pt)
    m("title")
  })}
  let author-front()={
    title()
    if people.len()>0{
      block(width:100%,below:8pt,people.map(a=>{
        let marks=affiliation(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for a in people{
        let details=(a.at("address",default:""),if a not in contacts{a.at("email",default:"")},if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
      for a in contacts{
        field("Corresponding author:",[#a.name#if has(a.at("email",default:"")){[; #a.email]}])
      }
    }
    if not blind{field("Correspondence address:",m("correspondence_address"));field("Author ORCIDs:",m("orcid_list"));if has(s("correspondence")){s("correspondence");parbreak()}}
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:9.7pt,hanging-indent:0.5in)}
    else{s("bib_manual")}
  }
  let table-content(body)=context{
    let start=here()
    counter("setac-table-note").update(0)
    {
      show footnote:f=>{
        counter("setac-table-note").step()
        context{let mark=numbering("a",counter("setac-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<setac-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<setac-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,align(left,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<setac-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(left,[#strong(p.number) #p.title]));if p.translated!=none{block(width:100%,align(left,p.translated))}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-content(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(width:100%,align(left,p.note))}
    p.footnotes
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
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:14pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let record(f)=context{
    let p=oni-parts(f)
    let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:())}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<setac-art>])
  }
  let collect(doc,only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      record(f)
      if not only{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        block(width:100%,align(left,[#f.supplement #if n!=none{n} #if f.kind==table{[is included after the references.]}else{[is supplied separately.]}]))
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:()))<setac-art>])
      if not only{block([Table is included after the references.])}
    }
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<setac-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context{if not query(<setac-source-note>).any(m=>m.value==e.note.location()) and not query(<setac-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let caption(x)=if x.n!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}else{x.title}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Add a distinct description for this figure.]} else {values.join("; ")}]))
  let replay(kind,legends:false,art-only:false)=context{
    let items=query(<setac-art>).map(m=>m.value).filter(v=>v.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=caption(x)
      if kind==table{
        if cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
        table-content(x.body)
      }else if not legends{align(center,x.body)}
      if kind!=table{
        if art-only{none}
        else if cap!=none{block(width:100%,cap)}
      }
      if not art-only{
        if kind==image{alt-line(meaningful-alt(x.body,x.title))}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }
    }
  }
  let section(k,t)={
    if has(s(k)){
      let c=s(k)
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none,t)}
      oni-run-in-headings(c)
      parbreak()
    }
  }
  let title-data(k)=if has(s(k)){s(k)}else if has(s(k+"-blind")){s(k+"-blind")}else{none}
  let backmatter()=if not blind{
    heading(numbering:none)[Data availability statement]
    title-data("data-availability")
    heading(numbering:none)[Funding]
    if has(s("funding")){s("funding")}else if m("funding_status")=="none"{[None declared.]}
    heading(numbering:none)[Conflicts of interest]
    if has(s("competing-interests")){s("competing-interests")}else if m("conflict_status")=="none"{[None declared.]}
    section("acknowledgements",[Acknowledgments])
    section("author-contributions",[Author contributions])
    if has(title-data("ethics")){heading(numbering:none)[Ethical Statement];title-data("ethics")}
    section("ai-disclosure",[Declaration of AI use])
  }
  let body()={
    section("introduction",[Introduction]);section("methods",[Materials and methods]);section("results",[Results]);
    oni-run-in-headings(s("body"));section("discussion",[Discussion]);section("conclusion",[Conclusion]);
    s("tables");s("figures");render-appendix()
  }
  let cover()=if not blind{title();section("cover-letter",[Cover letter]);if has(s("competing-interests")) or m("conflict_status")=="none"{heading(numbering:none)[Conflicts of interest];if has(s("competing-interests")){s("competing-interests")}else{[None declared.]}}}else{title()}
  if mode=="title-page"{author-front();backmatter();return}
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{title();section("supporting-information",[Supporting information]);if has(s("supporting-information")){refs-list()};return}
  if mode in ("figures-file","tables-file","legends-file"){
    set footnote.entry(separator:none)
    collect(body(),only:true)
    if mode=="tables-file"{heading(numbering:none)[Tables];replay(table)}
    else if mode=="legends-file"{heading(numbering:none)[Figure legends];replay(image,legends:true);s("figure-legends")}
    else{replay(image,art-only:true)}
    return
  }
  author-front()
  if not blind{backmatter()}
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0{field("Keywords:",meta.keywords_list.join(", "))}
  if has(s("key-points")) or m("target_journal",default:"etc")=="ieam"{heading(numbering:none)[Key Points];if has(s("key-points")){s("key-points");parbreak()}}
  collect(body())
  refs-list()
  context if query(<setac-art>).any(m=>m.value.kind==table){heading(numbering:none)[Tables];replay(table)}
  context if query(<setac-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure legends];replay(image,legends:true);s("figure-legends")}
  if mode=="review-copy"{
    context if query(<setac-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];replay(image,art-only:true)}
    if has(s("supporting-information")){pagebreak(weak:true);section("supporting-information",[Supporting information])}
    if not blind and has(s("cover-letter")){pagebreak(weak:true);cover()}
    for (key,label) in (("data-availability",[Nonidentifying data availability statement]),("ethics",[Nonidentifying ethical statement])){if has(s(key+"-blind")) and (blind or has(s(key))){heading(numbering:none,label);s(key+"-blind")}}
  }else{
    if has(s("supporting-information")){block([Supporting information is supplied separately.])}
    if not blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
