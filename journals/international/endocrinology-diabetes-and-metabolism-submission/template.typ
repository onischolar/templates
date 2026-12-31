#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  let kind=m("article_type",default:"original")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:10pt)
    if has(m("short_title")){m("short_title")}
    h(1fr);counter(page).display("1")
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  set table(inset:5pt,align:left+top)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  
  show footnote.entry:e=>context if not query(<edm-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<edm-endnote>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<edm-source-note>).any(m=>m.value==e.note.location())){e}
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){parbreak();[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The authors declare no conflicts of interest.]}
  let details()={
    title()
    field([Running title:],m("short_title"));field([Article type:],(original:"Original Research Article",review:"Review",editorial:"Editorial",letter:"Letter to the Editor","registered-stage1":"Registered Report Stage 1","registered-stage2":"Registered Report Stage 2",case:"Case Report").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"));field([Telephone:],m("telephone"));field([Word count:],m("word_count"))
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
      if has(s("acknowledgements")) or has(s("funding")) or has(conflict()){
        heading(numbering:none,[Acknowledgments]);s("acknowledgements");parbreak();field([Funding:],s("funding"))
      }
      field([Author contributions (CRediT):],s("author-contributions"))
      field([CRediT:],s("credit"))
    }else{field([Funding:],safe("funding"))}
    field([Conflict of interest statement:],conflict());field([Data availability statement:],safe("data-availability"))
    if mode=="title"{field([Ethics approval:],safe("ethics"));field([Patient consent:],safe("consent"));field([Clinical trial registration:],safe("trial-registration"))}
    field([Permission to reproduce material:],safe("permission-to-reproduce"))
  }
  let abstract()={
    let parts=(("abstract-background",[Introduction]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let filled=has(s("abstract")) or has(safe("trial-registration")) or has(s("abstract-discussion")) or parts.any(p=>has(s(p.first())))
    let permitted=kind!="case"
    if filled{
      if permitted or mode=="complete"{
        heading(numbering:none,[Abstract]);s("abstract");parbreak()
        let structured=m("structured_abstract",default:true)
        if parts.any(p=>has(s(p.first()))){
          for (k,l) in parts{if structured{field([#l:],if has(s(k)){s(k)}else{[]})}else if has(s(k)){s(k);parbreak()}}
        }
        s("abstract-discussion");parbreak();field([Clinical trial registration:],safe("trial-registration"))
      }else{[An abstract is not included for this article type; it remains available in the complete manuscript.];parbreak();field([Clinical trial registration:],safe("trial-registration"))}
    }
    if meta.keywords_list.len()>0{if kind!="case" or mode=="complete"{field([Keywords:],meta.keywords_list.join(", "))}else{[Case reports do not include keywords; the complete manuscript retains your keywords.];parbreak()}}
  }
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Materials and Methods]),("results",if kind=="registered-stage1"{[Pilot Results]}else{[Results]}),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("materials and methods","materials & methods")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let in-methods=false
    let ethics-done=false
    let ethical()={field([Ethics approval:],safe("ethics"));field([Patient consent:],safe("consent"))}
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{if not ethics-done{ethical();ethics-done=true};in-methods=false}
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{if j==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent"))){heading[Materials and Methods];emit(j);ethical();ethics-done=true}else{emit(j,head:true)};done.push(j)}}
        x;if i not in done{emit(i);done.push(i)};if i==1{in-methods=true}
      }else{x}
    }
    if in-methods and not ethics-done{ethical();ethics-done=true}
    for i in range(parts.len()){if i not in done{if i==1 and not ethics-done and (has(safe("ethics")) or has(safe("consent"))){heading[Materials and Methods];emit(i);ethical();ethics-done=true}else{emit(i,head:true)}}}
    if not ethics-done{ethical()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true,app:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((app:app,kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<edm-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied separately.]}else{[appears after References.]}])}
    }
    show table:t=>pdf.artifact([#metadata((app:app,kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<edm-art> #if not only and markers{[Unnumbered table appears after References.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<edm-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,where-app:none)=context for (i,p) in query(<edm-art>).map(m=>m.value).filter(v=>v.kind==kind and (where-app==none or v.app==where-app)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("edm-note").update(0)
      {
        show footnote:f=>{counter("edm-note").step();context{let index=counter("edm-note").get().first() - 1;let n=range(calc.floor(index/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(index,4))).join();[#super(n)#metadata((loc:f.location(),table:i,app:p.app,mark:n,body:f.body))<edm-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<edm-table-note>).filter(m=>m.value.table==i and m.value.app==p.app){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices(only:false)=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    capture(s("appendix"),only:only,app:true)
  }
  let supp()={
    title()
    part("supplementary",[Supplementary material])
    if mode=="supplement"{refs()}
  }
  let cover()={
    title()
    if named{
      part("cover-letter",[Cover letter])
      field([Author contributions (CRediT):],s("author-contributions"));field([Author agreement:],s("author-agreement"))
      field([Reviewer suggestions:],s("reviewer-suggestions"))
    }
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);appendices(only:true);replay(table)}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="cover"{cover()}
  else if mode=="graphical"{
    set page(width:5.5in,height:5.5in,margin:0pt,header:none,footer:none)
    set text(font:latin-sans,size:14pt)
    show image:set image(width:100%,height:auto)
    show figure.where(kind:image):f=>{let p=oni-parts(f);if p!=none{p.body}else{f.body}}
    s("graphical-abstract")
  }
  else{
    details()
    if (has(s("body")) or has(s("abstract")) or ("abstract-background","methods","results","discussion").any(k=>has(s(k)))){pagebreak(weak:true)}
    abstract()
    capture(if kind=="case"{show heading:it=>it.body;clean-body()}else{clean-body()})

    
    field([AI disclosure:],safe("ai-disclosure"))
    capture({s("tables");s("figures")},markers:false)
    if has(s("bibliography")) or has(s("bib_manual")){refs()}
    context if query(<edm-art>).any(m=>m.value.kind==table and not m.value.app){pagebreak(weak:true);replay(table,where-app:false)}
    context if query(<edm-art>).any(m=>m.value.kind==image and not m.value.app) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,graphics:false,where-app:false);s("figure-legends")}
    if has(s("appendix")){
      pagebreak(weak:true);appendices()
      context if query(<edm-art>).any(m=>m.value.kind==table and m.value.app){pagebreak(weak:true);replay(table,where-app:true)}
      context if query(<edm-art>).any(m=>m.value.kind==image and m.value.app){heading(numbering:none,[Appendix figure legends]);replay(image,where-app:true)}
    }
    if mode=="complete"{
      context if query(<edm-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,graphics:true,art-only:true)}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){pagebreak(weak:true);cover()}
    }else{
      if has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}
      if has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
