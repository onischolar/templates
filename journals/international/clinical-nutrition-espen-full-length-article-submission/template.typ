#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set par.line(numbering:if mode in ("main","initial") and g("line_numbers")!=false{"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:10pt)
  set heading(numbering:"1.1.")
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none and h.body not in ([Acknowledgement],[Acknowledgments],[References],[Acknowledgements]){numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:7.8pt))
  show table.cell: set par(leading:lead,spacing:lead)
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let address-owner=g("present_address_author")
  let address-linked=has(g("present_address")) and has(address-owner) and authors.filter(a=>a.name==address-owner).len()==1
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(a.at("orcid",default:"")){[ (#a.orcid)]}#if a.at("corresponding",default:false){super("*")}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if address-linked and a.name==address-owner{footnote([Present address: #g("present_address")])}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{
      author-line()
      pair([Collaborative author group],g("group_name"))
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      
      if not address-linked and has(g("present_address")){pair([Present address],if has(address-owner){[#address-owner — #g("present_address")]}else{g("present_address")})}
      for a in authors.filter(a=>not a.at("corresponding",default:false) and has(a.at("email",default:"")) and a.email!=mail){pair([Author email],[#a.name — #a.email])}
    }

  }
  let abstract-page()={
    let parts=(("abstract-background",[Background & Aims]),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (k,label) in parts{pair(label,s(k))}
    }
    pair([Trial registration],priv("trial-registration"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if named{field([Acknowledgements],s("acknowledgements"))}
    if has(s("body")) or has(fund){heading(numbering:none,[Funding statement]);fund;parbreak()}
    field([Role of the funder],priv("funder-role"))
    if has(s("body")) or has(conflict-value){heading(numbering:none,[Conflict of interest]);conflict-value;parbreak()}
    if named and (has(s("body")) or has(s("author-contributions")) or has(s("author-statement"))){heading(numbering:none,[Author contributions]);s("author-contributions");parbreak();s("author-statement");parbreak()}
    field([Data availability],priv("data-availability"))
  }
  let methods-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Materials and methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Materials and methods] and e.body in ([Methods],[Materials and Methods],[Patients and Methods],[Patients and methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent").any(k=>has(priv(k)))){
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
  let destination(k)=if k==table{[is presented after the reference list.]}else{[is supplied separately. Choose Export file → Separate figures.]}
  let capture(content,source-only:false,inline:none)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      if inline!=none and f.kind==table{inline(f);return}
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>if inline!=none{t}else{pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] #destination(table)])}
    ])}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none,caption:none)={
    counter("local-table-note").update(0)
    context {
      {show footnote:f=>{
        counter("local-table-note").step()
        context {
          let index=counter("local-table-note").get().first()
          let mark=numbering("a",index)
          [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      };block(sticky:caption!=none,body)}
      if caption!=none{block(width:100%,above:7pt,below:4pt,caption)}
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
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}
        if mode!="figures"{cap;if p.translated!=none{block(sticky:p.note!=none,p.translated)};if p.note!=none{block(p.note)};p.footnotes}
      }
    }
  }
  let inline-table(f)=context{
    let p=oni-parts(f)
    if p==none{f}else{table-with-notes(p.body,f.location(),caption:p.captions,note:p.note);p.footnotes}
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
    set figure(numbering:"S1")
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  let graph()=if has(s("graphical-abstract")){heading(numbering:none,[Graphical abstract]);{set figure(numbering:none);block(width:130mm,s("graphical-abstract"))}}
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter")}}
  else if mode=="response"{title();if named{s("response-to-reviewers")}}
  else if mode=="graphical"{title();graph()}
  else if mode=="conflict"{title();field([Conflict of interest],conflict-value)}
  else if mode=="author-statement"{title();if named{field([Author contributions],s("author-contributions"));field([Additional contribution details],s("author-statement"))}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture({combined();appendices()},source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");if mode=="legends"{field([Additional figure captions],s("figure-legends"))}}
  }else{
    title-page()
    abstract-page()
    field([Abbreviations],s("abbreviations"))
    if mode=="initial"{show figure.where(kind:table):inline-table;combined()}else{capture(combined(),inline:if mode=="main"{inline-table}else{none})}
    declarations()
    if mode=="initial"{show figure.where(kind:table):inline-table;if named{field([Group members],s("group-members"))};appendices()}else{capture({if named{field([Group members],s("group-members"))};appendices()},inline:if mode=="main"{inline-table}else{none})}
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],priv("ai-declaration"))
    refs()
    context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if mode!="initial" and (query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends"))){
      pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]})
      replay(image,legends:mode!="complete");field([Additional figure captions],s("figure-legends"))
    }
    if mode=="initial"{field([Additional figure captions],s("figure-legends"))}
    if mode=="complete"{supplement();if named{field([Response to reviewers],s("response-to-reviewers"));};if has(s("graphical-abstract")){pagebreak(weak:true);graph()};if named{field([Cover letter],s("cover-letter"))}}else{
      if has(s("supplementary")) or has(s("supplementary-caption")){[Supporting material is submitted separately. Choose Export file → Supplementary material.];parbreak()}
      if has(s("graphical-abstract")){[The graphical abstract is submitted separately. Choose Export file → Graphical abstract.];parbreak()}
      if named and has(s("response-to-reviewers")){[The response is supplied separately. Choose Export file → Response to reviewers.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is submitted separately. Choose Export file → Cover letter.];parbreak()}
    }
  }
}
