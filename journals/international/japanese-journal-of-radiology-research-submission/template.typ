#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=meta.at("document_mode",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=5pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:10pt)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none and h.body not in ([Acknowledgement],[Acknowledgments],[References],[Acknowledgements]){numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show figure: set block(above:12pt,below:12pt)
  show figure.caption: set par(leading:lead,spacing:lead,justify:false)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}

  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("present_address",default:"")){[ (Present address: #a.present_address)]}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    pair([Article type],g("article_type"))
    pair([Text word count],g("word_count"))
    if named{
      author-line()
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
    }
    if named{field([Acknowledgments],s("acknowledgements"))}
  }
  let abstract-page()={
    let parts=((("abstract-objective",),[Purpose]),(("abstract-methods",),[Materials and methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusion]))
    let structured=parts.any(p=>p.first().any(k=>has(s(k))))
    if has(s("abstract")) or structured{
      heading(numbering:none,[Abstract])
      if g("article_type") in ("Original article","Technical note",""){
        for (ks,label) in parts{let v=ks.map(s).filter(has);if label==[Purpose] and has(s("abstract")){v.insert(0,s("abstract"))};pair(label,v.join([ ]))}
      }else{(s("abstract"),..parts.map(p=>p.first().map(s).filter(has).join([ ]))).filter(has).join([ ]);parbreak()}
    }
    pair([Trial registration],priv("trial-registration"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    heading(numbering:none)[Declaration]
    field([Funding],priv("funding"),level:2)
    heading(level:2,numbering:none)[Competing Interest]
    if has(conflict-value){conflict-value}
    parbreak()
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed Consent],priv("consent"),level:2)
    heading(level:2,numbering:none)[Data Availability]
    if has(priv("data-availability")){priv("data-availability")}
    parbreak()
    if named{field([Author contributions],s("author-contributions"),level:2)}
  }
  let methods-extra()=field([Use of AI tools],priv("ai-declaration"),level:2)
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Materials and methods],[Results],[Discussion])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and methods] and e.body in ([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods],[Patients and methods])) or (l==[Conclusion] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and has(priv("ai-declaration"))){
      heading(level:1,labels.at(i))
      if i==1{methods-extra()}
      s(keys.at(i));parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{methods-extra()}
        s(keys.at(i));parbreak();done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if mode=="complete"{[is presented after the reference list.]}else if k==table{[appears after the reference list.]}else{[is supplied separately. Choose Export file → Separate figures.]}
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false,caption-only:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:6pt,below:7pt,sticky:kind==table and not caption-only or p.translated!=none or p.note!=none,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        align(left,cap)
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}else{
          cap
          if p.translated!=none{block(sticky:p.note!=none,p.translated)}
          if p.note!=none{block(p.note)}
          p.footnotes
        }
      }
    }
  }
  let appendices()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);part=1}
      for e in nodes{
        if e.func()==heading and e.depth==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{if named{title-page();field([Cover letter],s("cover-letter"));field([Author contributions],s("author-contributions"))}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="secondary-abstract"{field([Secondary abstract],s("secondary-abstract"))}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");if mode=="legends"{field([Additional figure captions],s("figure-legends"))}}
  }else{
    title-page()
    if has(s("abstract")) or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions","body").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    if has(s("secondary-abstract")){
      if mode=="complete"{field([Secondary abstract],s("secondary-abstract"))}
      else{block([The secondary abstract is provided in a separate file for entry in the submission system.])}
    }
    if ("body","introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
    set page(numbering:"1",number-align:bottom+right)
    counter(page).update(1)
    capture(combined())
    if has(s("appendix")){pagebreak(weak:true);capture(appendices())}
    if ("body","introduction","methods","results","discussion","funding","competing-interests","ethics","consent","data-availability").any(k=>has(s(k))){pagebreak(weak:true);declarations()}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true)}
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,[Figure legends])
      
      replay(image,legends:true);field([Additional figure captions],s("figure-legends"))
      if mode=="complete"{pagebreak(weak:true);replay(image)}
    }
    if mode=="complete"{supplement();if named and has(s("cover-letter")){heading(numbering:none,[Cover letter]);s("cover-letter")}}else{
      if has(s("supplementary")) or has(s("supplementary-caption")){[Supporting material is submitted separately. Choose Export file → Supplementary material.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is submitted separately. Choose Export file → Cover letter.];parbreak()}
    }
  }
}
