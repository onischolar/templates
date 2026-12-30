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
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right,
    header:if has(m("short_title")) and mode in ("manuscript","complete"){align(left,text(size:10pt,m("short_title")))}else{none})
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:9pt) if m("line_numbers")==true and mode in ("manuscript","complete")
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset:5pt)
  show figure.where(kind:table):set figure(numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  set figure.caption(separator:[. ])
  let pair(l,v)=if has(v){block([*#l:* #v]);parbreak()}
  let sec(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }

  let title-page()={
    if has(meta.title){block(sticky:true,strong(meta.title))}
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      let addresses=authors.filter(a=>has(a.at("present_address",default:"")))
      if authors.len()>0{authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",all.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}
      ]).join([, ]);parbreak()}
      for (i,u) in all.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in addresses{pair([Present address],[#a.name: #a.at("present_address")])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],[#a.name; #a.at("email",default:"")])}
      pair([Correspondence address],m("correspondence_address"))
      s("correspondence");parbreak()
      sec([Collaborators],s("collaborators"))
    }
    pair([Running short title],m("short_title"))
    for (k,l) in (("abstract_word_count",[Abstract word count]),("wtpa_word_count",[What this paper adds word count]),("word_count",[Main text word count]),("table_count",[Number of tables]),("figure_count",[Number of figures])){pair(l,m(k))}
  }
  let starts(l,v)=if has(v){pagebreak(weak:true);sec(l,v)}
  let abstract-page()={
    let parts=((("abstract-objective","abstract-background"),[Objective]),(("abstract-design",),[Design]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions"),[Conclusion]))
    if has(s("abstract")) or parts.any(x=>x.first().any(k=>has(s(k)))) or has(m("trial_registration")){
      pagebreak(weak:true)
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,l) in parts{pair(l,keys.map(s).filter(has).join([ ]))}
      pair([Trial registration],m("trial_registration"))
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-part()={
    let keys=("introduction","methods","results","discussion","conclusions")
    let labels=([Introduction],[Methods],[Results],[Discussion],[Conclusions])
    let body=s("body")
    let nodes=body.at("children",default:(body,))
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and methods],[Materials and Methods],[Patients and Methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])))))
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
      pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<ejves-art>])
      if not only{block(width:100%,align(center,[#p.number — #if f.kind==table{[supplied separately.]}else{[artwork supplied separately.]}]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,footnotes:none))<ejves-art>
      #if not only{block(width:100%,[Unnumbered table is supplied separately.])}
    ])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:_=>[]
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context if mode not in ("manuscript","figures","tables") and not query(<ejves-table-note>).any(m=>m.value.loc==e.note.location()){e}
  set footnote.entry(separator:none) if mode in ("manuscript","figures","tables")
  let table-with-notes(body,i,note:none)={
    counter("ejves-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("ejves-table-note").step()
        context {
          let mark=numbering("a",counter("ejves-table-note").get().first())
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<ejves-table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<ejves-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind:image,legends:false)=context for (i,p) in query(<ejves-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    let cap=if p.number!=none{block(width:100%,sticky:kind==table,[#strong(p.number) #p.title])}
    if kind==table{cap;table-with-notes(p.body,i,note:p.note)}
    else{if not legends{align(center,p.body)};cap}
    if p.translated!=none{block(p.translated)}
    if kind!=table and p.note!=none{block(p.note)}
    p.footnotes
  }


  let backmatter()={
    if has(priv("ethical-statement")){sec([Research ethics],priv("ethical-statement"))}
    if has(priv("consent")){sec([Informed consent],priv("consent"))}
    if has(priv("data-availability")){sec([Data availability],priv("data-availability"))}
    let ack=if named{s("acknowledgements")}else{none}
    let fund=priv("funding")
    let coi=priv("competing-interests")
    if has(ack) or has(fund) or has(coi) or has(priv("role-of-funding")) or has(priv("ai-disclosure")) or m("funding_status")=="none" or m("coi_status")=="none"{
      pagebreak(weak:true)
      sec([Acknowledgements],ack)
      if has(fund){sec([Funding],fund)}else if named and m("funding_status")=="none"{sec([Funding],[None.])}
      sec([Role of the funding source],priv("role-of-funding"))
      if has(coi){sec([Conflict of interest],coi)}else if named and m("coi_status")=="none"{sec([Conflict of interest],[None.])}
      if named{sec([Author contributions],s("author-contributions"))}
      sec([Declaration of generative AI and AI-assisted technologies],priv("ai-disclosure"))
    }else if named{sec([Author contributions],s("author-contributions"))}
  }
  let supplement()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    sec([Supplementary material],s("supplementary"))
    sec([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){heading(numbering:none)[Appendix];counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  }
  let graph()={show figure.where(kind:image):f=>f.body;show figure.caption:none;s("graphical-abstract")}
  show footnote:f=>[ (#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  if mode=="figures"{capture(combined(),only:true);replay();sec([Additional figure legends],s("figure-legends"))}
  else if mode=="graphical"{graph()}
  else if mode=="cover-letter"{if named{title-page();starts([Cover letter],s("cover-letter"))}}
  else if mode=="mcq"{sec([Multiple choice questions],s("multiple-choice-questions"))}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-page()
    starts([What this paper adds],s("what-this-paper-adds"))
    abstract-page()
    if ("body","introduction","methods","results","discussion","conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    if mode=="manuscript"{capture(combined())}else{combined()}
    backmatter()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if mode=="manuscript"{
      context if query(<ejves-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none)[Figure legends];replay(legends:true);s("figure-legends")
      }
      context if query(<ejves-art>).any(x=>x.value.kind==table){
        pagebreak(weak:true);heading(numbering:none)[Tables];replay(kind:table)
      }
    }else{starts([Additional figure legends],s("figure-legends"))}
    if mode=="complete"{
      if ("supplementary","supplementary-caption","appendix").any(k=>has(s(k))){pagebreak(weak:true);supplement()}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graph()}
      starts([Multiple choice questions],s("multiple-choice-questions"))
      if named{starts([Cover letter],s("cover-letter"))}
    }else{
      if ("supplementary","supplementary-caption","appendix").any(k=>has(s(k))){[Supplementary material is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
      if has(s("multiple-choice-questions")){[Multiple choice questions are supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
