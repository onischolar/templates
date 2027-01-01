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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]} #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{emph(h.body)}]))
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show figure: set block(above:12pt,below:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if mode in ("main","complete") and g("line_numbers")==true
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  let conflict-value=if has(priv("competing-interests")){priv("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
  let fund=if has(priv("funding")){priv("funding")}else if g("funding_status")=="none"{[No specific funding was received for this work.]}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let author-line()={
    if authors.len()>0{
      authors.enumerate().map(((i,a))=>[#a.name#if has(g("author_degrees").split(";").at(i,default:"")){[, #g("author_degrees").split(";").at(i)]}#if g("equal_contribution")=="yes" and i < 2{super("*")}#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
  }
  let title-page()={
    title()
    if named{
      author-line()
      let corresponding=authors.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{corresponding=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
      pair([Corresponding author],corresponding.map(a=>a.name).join(", "))
      let mail=if has(g("correspondence_email")){g("correspondence_email")}else{corresponding.at(0,default:(:)).at("email",default:"")}
      pair([Email],mail)
      pair([Postal address],g("correspondence_address"))
      if g("equal_contribution")=="yes" and authors.len()>=2{[#"*" Contributed equally as co-first authors.];parbreak()}
    }
    pair([Running title],g("running_title"))
    if named {
      [*Conflict of Interest Disclosures:* #if has(conflict-value){conflict-value}];parbreak()
      [*Funding/Support:* #if has(fund){fund}];parbreak()
      [*Role of Funder/Sponsor:* #if has(s("funder-role")){s("funder-role")}];parbreak()
      field([Financial Disclosure],s("financial-disclosure"))
      field([Clinical Trial registry name and registration number],priv("trial-registration"))
      field([Abbreviations],s("abbreviations"))
      field([Data Sharing Statement],priv("data-availability"))
      if has(s("author-contributions")){pagebreak(weak:true);field([Contributors’ Statements],s("author-contributions"))}
      if has(s("acknowledgements")) or has(s("ai-writing")){
        heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak()
        field([AI-assisted writing],s("ai-writing"),level:2)
      }
    }
  }
  let abstract-rows=(("abstract-objective",[Objective]),("abstract-methods",[Patients and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  let abstract-page()={
    if has(s("abstract")) or abstract-rows.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (k,l) in abstract-rows{pair(l,s(k))}
    }
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let declarations()={
    if not named{field([Conflicts of interest],priv("competing-interests"));field([Funding],priv("funding"));field([Data availability],priv("data-availability"));field([Trial registration],priv("trial-registration"))}
  }
  let methods-extra()={
    field([Ethics approval],priv("ethics"),level:2)
    field([Informed consent],priv("consent"),level:2)
  }
  let research-ai()=if has(priv("ai-declaration")){field([AI use in the research],priv("ai-declaration"),level:2)}
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion","conclusion")
    let labels=([Introduction],[Methods],[Results],[Discussion],[Conclusions])
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Methods],[Materials and Methods],[Materials and methods],[Patients and Methods],[Patients and methods])) or (l==[Conclusions] and e.body==[Conclusion]))))
    let done=()
    let in-methods=false
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent","ai-declaration").any(k=>has(priv(k)))){
      heading(level:1,numbering:none,labels.at(i))
      if i==1{methods-extra()}
      s(keys.at(i));parbreak()
      if i==1{research-ai()}
    }
    for (n,e) in nodes.enumerate(){
      if in-methods and e.func()==heading and e.depth==1{research-ai();in-methods=false}
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        if i==1{methods-extra();in-methods=true}
        s(keys.at(i));parbreak();done.push(i)
      }else{e}
    }
    if in-methods{research-ai()}
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(k)=if k==table{[is supplied separately.]}else{[is supplied separately.]}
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
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        if not caption-only{table-with-notes(p.body,i,note:p.note)}
      }else{
        if not legends{align(center,p.body)}
        cap
        if p.translated!=none{block(sticky:p.note!=none,p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }
    }
  }
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let alt-list()=context{
    let items=query(<art-item>).map(m=>m.value).filter(x=>x.kind==image)
    if items.len()>0{
      heading(numbering:none,[Alt text])
      for p in items{
        let alts=alt-values(p.body).filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(p.title).replace(regex("[[:space:]]+")," ")).dedup()
        [#p.supplement #p.n: #if alts.len()>0{alts.join("; ")}else{[Add alternative text describing the content of this figure for readers who cannot see it.]}];parbreak()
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
    appendices()
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{s("cover-letter");field([AI-assisted writing],s("ai-writing"))}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");field([Additional figure captions],s("figure-legends"))}
  }else{
    title-page()
    if mode=="complete" and named and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}
    abstract-page()
    capture(combined())
    declarations()
    refs()
    if mode=="complete"{context if query(<art-item>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}}
    else{context if query(<art-item>).any(x=>x.value.kind==table){heading(numbering:none,[Table titles]);replay(table,legends:true,caption-only:true)}}
    context if query(<art-item>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading(numbering:none,if mode=="complete"{[Figures and legends]}else{[Figure legends]})
      replay(image,legends:mode!="complete");field([Additional figure captions],s("figure-legends"))
    }
    if mode=="complete"{supplement(); if named{field([Cover letter],s("cover-letter"))}}else{
      if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-caption")){[Appendices and supporting material are submitted separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is submitted separately.];parbreak()}
    }
    if mode=="complete"{context if query(<art-item>).any(x=>x.value.kind==image){pagebreak(weak:true)}}
    alt-list()
  }
}
