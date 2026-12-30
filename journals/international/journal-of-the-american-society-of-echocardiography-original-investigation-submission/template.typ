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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:12pt,sticky:true)
  set table(inset:5pt)
  show table:set par(leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set figure.caption(separator:[: ])
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let sec(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()=if has(meta.title){block(sticky:true,strong(meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let title-page()={
    if has(meta.title){block(sticky:true,[#strong(meta.title)#if has(s("abbreviations")){footnote(s("abbreviations"))}])}
    else if has(s("abbreviations")){[#strong[Abbreviations]#footnote(s("abbreviations"))];parbreak()}
    pair([Word count],m("word_count"))
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      let addresses=authors.filter(a=>has(a.at("present_address",default:"")))
      let degrees=m("author_degrees").split(";")
      if authors.len()>0{
        authors.enumerate().map(((i,a))=>[
          #a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",all.position(x=>x==u)+1)).join(","))}#if a in addresses{super(str(addresses.position(x=>x==a)+1))}
        ]).join([, ]);parbreak()
      }
      for (i,u) in all.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for (i,a) in addresses.enumerate(){[#super(str(i+1)) Present address (#a.name): #a.at("present_address")];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      for a in contacts{pair([Corresponding author],[#a.name; #a.at("email",default:"")])}
      pair([Postal address],m("correspondence_address"))
      s("correspondence");parbreak()
      pair([Social media],m("social_handle"))
      sec([Social media summary],s("social-media-summary"))
    }
  }
  let abstract-page()={
    let parts=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract];s("abstract");parbreak()
      for (k,l) in parts{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-part()={
    let keys=("introduction","methods","results","discussion","conclusions")
    let labels=([Introduction],[Methods],[Results],[Discussion],[Conclusions])
    let body=s("body")
    let nodes=body.at("children",default:(body,))
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])))))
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
      pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jase-art>])
      if not only{block(width:100%,align(center,[#p.number — #if f.kind==table{[presented after references.]}else{[artwork supplied separately.]}]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,footnotes:none))<jase-art>
      #if not only{block(width:100%,[Unnumbered table is presented after references.])}
    ])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:_=>[]
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if not query(<jase-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-with-notes(body,i,note:none)={
    counter("jase-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("jase-table-note").step()
        context {
          let mark=numbering("a",counter("jase-table-note").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<jase-table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<jase-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind:image,legends:false)=context for (i,p) in query(<jase-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    let cap=if p.number!=none{block(width:100%,sticky:kind==table,[#strong(p.number) #p.title])}
    if kind==table{cap;table-with-notes(p.body,i,note:p.note)}
    else{if not legends{align(center,p.body)};cap}
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }
  let central(legend-only:false)={
    if has(s("central-illustration")) or has(s("central-illustration-legend")){
      heading(numbering:none)[Central Illustration]
      {
        set figure(numbering:n=>"Central Illustration",supplement:[])
        if legend-only{
          show figure.where(kind:image):f=>context{
            let p=oni-parts(f)
            if p!=none{p.title;parbreak();p.translated;p.note;p.footnotes}
          }
          s("central-illustration")
        }else{s("central-illustration")}
      }
      s("central-illustration-legend");parbreak()
    }
  }
  let backmatter()={
    sec([Ethics approval],priv("ethical-statement"))
    sec([Informed consent],priv("consent"))
    if has(priv("funding")){sec([Funding],priv("funding"))}
    else if m("funding_status")=="none"{sec([Funding],[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
    sec([Role of the funding source],priv("role-of-funding"))
    if has(priv("competing-interests")){sec([Declarations of interest],priv("competing-interests"))}
    else if m("conflict_status")=="none"{sec([Declarations of interest],[None.])}
    if named{sec([Author contributions],s("author-contributions"));sec([Acknowledgments],s("acknowledgements"))}
    sec([Data availability],priv("data-availability"))
    sec([Declaration of generative AI and AI-assisted technologies in the writing process],priv("ai-disclosure"))
  }
  let supplement()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    sec([Supplementary material],s("supplementary"));sec([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){heading(numbering:none)[Appendix];counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  }
  if mode=="highlights"{sec([Highlights],s("highlights"))}
  else if mode=="central"{central()}
  else if mode=="figures"{capture(combined(),only:true);replay();sec([Additional figure legends],s("figure-legends"))}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    title-page()
    if has(s("body")) or has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions","introduction","methods","results","discussion","conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    if mode=="manuscript"{capture(combined())}else{combined()}
    backmatter()
    refs()
    if mode=="manuscript"{context if query(<jase-art>).len()>0{heading(numbering:none)[Figure legends];replay(legends:true)}}
    sec([Additional figure legends],s("figure-legends"))
    central(legend-only:mode=="manuscript")
    if mode=="manuscript"{context if query(<jase-art>).any(x=>x.value.kind==table){heading(numbering:none)[Tables];replay(kind:table)}}
    if mode=="complete"{sec([Highlights],s("highlights"));supplement()}
    else{
      if has(s("highlights")){[Highlights are supplied separately.];parbreak()}
      if ("supplementary","supplementary-caption","appendix").any(k=>has(s(k))){[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
