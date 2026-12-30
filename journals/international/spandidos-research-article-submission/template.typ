#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=m("document_mode")
  let authors=if named{meta.authors}else{()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:1.25cm)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set table(inset:5pt)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set figure.caption(separator:[. ])
  let pair(l,v)=if has(v){block([*#l:* #v]);parbreak()}
  let sec(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let title-page()={
    if has(meta.title){block(sticky:true,strong(meta.title))}
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      let equal=m("equal_contributors").split(";")
      if authors.len()>0{
        authors.map(a=>[
          #a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}#if a.name in equal{super("*")}#if has(a.at("orcid",default:"")){[ (#a.orcid)]}
        ]).join([, ]);parbreak()
      }
      for (i,u) in all.enumerate(){[#super(str(i+1)) #u];parbreak()}
      if has(m("equal_contributors")){[\* Equal contribution: #m("equal_contributors")];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],[#a.name; #a.at("email",default:"")])}
      pair([Postal address],m("correspondence_address"))
      s("correspondence");parbreak()
    }
    pair([Abbreviations],s("abbreviations"))
    if meta.keywords_list.len()>0{pair([Key words],meta.keywords_list.join(", "))}
    if has(m("running_title")){
      pair([Running title],if named and authors.len()>0{[ #upper(m("running_title_prefix"))#if has(m("running_title_prefix")){[: ]}#upper(m("running_title")) ]}else{upper(m("running_title"))})
    }
  }
  let abstract-page()=sec([Abstract],s("abstract"))
  let body-part()={
    let keys=("introduction","methods","results","discussion","conclusions")
    let labels=([Introduction],[Materials and methods],[Results],[Discussion],[Conclusions])
    let body=s("body")
    let nodes=body.at("children",default:(body,))
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and methods] and e.body in ([Methods],[Materials and Methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])))))
    let done=()
    let emit(i)=sec(labels.at(i),s(keys.at(i)))
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        slots.at(keys.at(i),default:[])
        if i==2 and e.body in ([Results and Discussion],[Results and discussion]) and idx.at(3)==none{s("discussion");done.push(3)}
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={body-part();s("tables");s("figures")}
  let capture(doc,only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{if not only{f};return}
      pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<spand-art>])
      if not only{block(width:100%,align(center,[#p.number — #if f.kind==table{[supplied separately.]}else{[artwork supplied separately.]}]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,footnotes:none))<spand-art>
      #if not only{block(width:100%,[Unnumbered table is supplied separately.])}
    ])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:_=>[]
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode not in ("manuscript","figures","tables") and not query(<spand-table-note>).any(m=>m.value.loc==e.note.location()){e}
  set footnote.entry(separator:none) if mode in ("manuscript","figures","tables")
  let table-with-notes(body,i,note:none)={
    counter("spand-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("spand-table-note").step()
        context {
          let mark=numbering("a",counter("spand-table-note").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<spand-table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<spand-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind:image,legends:false)=context for (i,p) in query(<spand-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    let cap=if p.number!=none{block(width:100%,sticky:kind==table,[#strong(p.number) #p.title])}
    if kind==table{cap;table-with-notes(p.body,i,note:p.note)}
    else{if not legends{align(center,p.body)};cap}
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }

  let backmatter()={
    for (key,label) in (("acknowledgements",[Acknowledgements]),("funding",[Funding]),("data-availability",[Availability of data and materials]),("author-contributions",[Authors' contributions]),("ethical-statement",[Ethics approval and consent to participate]),("consent",[Patient consent for publication]),("competing-interests",[Competing interests])){
      heading(numbering:none,label)
      let value=priv(key)
      if has(value){value}else if not named{[Withheld for anonymous review.]}else{[Not applicable]}
      parbreak()
    }
    if named{sec([Authors' information],s("author-information"))}
    sec([Use of artificial intelligence tools],priv("ai-disclosure"))
  }
  let supplement()={
    show figure.where(kind:image):set figure(numbering:"S1", supplement:[Fig.])
    show figure.where(kind:table):set figure(numbering:"SI")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    sec([Supplementary material],s("supplementary"))
    sec([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){heading(numbering:none)[Appendix];counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  }
  if mode=="figures"{capture(combined(),only:true);replay();sec([Additional figure legends],s("figure-legends"))}
  else if mode=="tables"{capture(combined(),only:true);replay(kind:table)}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-page()
    if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
    abstract-page()
    if mode=="manuscript"{
      show footnote:f=>[ (#f.body)]
      capture(combined())
    }else{combined()}
    backmatter()
    refs()
    if mode=="manuscript"{context if query(<spand-art>).any(x=>x.value.kind==image){heading(numbering:none)[Figure legends];replay(legends:true)}}
    sec([Additional figure legends],s("figure-legends"))
    if mode=="complete"{supplement()}
    else if ("supplementary","supplementary-caption","appendix").any(k=>has(s(k))){[Supplementary material is supplied separately.];parbreak()}
  }
}
