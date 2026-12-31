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
  let lead=15.6pt
  let kind=m("article_type",default:"original")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:10pt)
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
  
  show footnote.entry:e=>context if not query(<jtt-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<jtt-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<jtt-inline-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables") or not query(<jtt-source-note>).any(m=>m.value==e.note.location())){e}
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
  let conflict()=if has(safe("competing-interests")){safe("competing-interests")}else if named and m("no_conflict",default:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
  let declarations()={
    if named{part("acknowledgements",[Acknowledgements]);field([Third-party assistance:],s("third-party-assistance"));field([Third-party submission:],s("third-party-submission"));field([AI disclosure:],s("ai-disclosure"))}
    if has(meta.title) or has(s("body")) or has(s("abstract")) or has(s("methods")) or has(s("introduction")){
      if named and (has(s("author-contributions")) or has(s("credit"))){heading(numbering:none,[Author Contributions]);s("author-contributions");s("credit");parbreak()}
      heading(numbering:none,[Statements and Declarations])
      let declaration(label,v)={
        heading(level:2,numbering:none,label)
        if has(v){v}else{[Not applicable]}
        parbreak()
      }
      declaration([Ethical considerations],safe("ethics"))
      declaration([Consent to participate],safe("consent"))
      declaration([Consent for publication],safe("consent-publication"))
      declaration([Declaration of conflicting interest],conflict())
      declaration([Funding statement],safe("funding"))
      declaration([Data availability],safe("data-availability"))
    }
    field([Permission to reproduce material:],safe("permission-to-reproduce"))
  }
  let details()={
    set par(leading:4pt,spacing:4pt)
    show heading:set block(above:8pt,below:3pt,sticky:true)
    title()
    field([Article type:],(original:"Original Article",review:"Systematic Review",preliminary:"Preliminary Communication",case:"Case Report",education:"Education and Practice",editorial:"Editorial (Invited)",focus:"Focus (Invited)",opinion:"Opinion (Invited)",letter:"Letter").at(kind))
    if named{
      authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ]);parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for (i,a) in c.enumerate(){field(if i==0{[Corresponding author (journal correspondence):]}else{[Co-corresponding author:]},a.name);field([Email:],a.at("email",default:""));field([ORCID:],a.at("orcid",default:""))}
      field([Postal address:],m("correspondence_address"))
      for a in authors{if a not in c{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""))}}
    }
    if named{field([Telephone:],m("telephone"));if mode=="title"{declarations()}}
  }
  let abstract()={
    let parts=((( "abstract-background","abstract-objectives"),[Introduction]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Discussion]))
    let filled=has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration"))
    if filled{
      if kind not in ("letter","editorial") or mode=="complete"{
        part("abstract",[Abstract])
        if parts.any(p=>p.first().any(k=>has(s(k)))){
          if not has(s("abstract")){heading(numbering:none,[Abstract])}
          for (ks,l) in parts{field([#l:],ks.map(s).filter(has).join([ ]))}
        }
        field([Clinical trial registration:],safe("trial-registration"))
      }else{[The abstract is not accepted for this article type. The complete manuscript retains it.];parbreak()}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    if (has(m("plain_language_title")) or has(s("plain-language-summary"))) and mode!="complete"{[The plain language title and summary are entered separately in the submission system.];parbreak()}
  }
  let pls()={field([Plain language title:],m("plain_language_title"));part("plain-language-summary",[Plain language summary])}
  let clean-body()={
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let idx(x)=if x.func()==heading and x.depth==1{parts.position(p=>lower(number-text(p.last()))==lower(number-text(x.body)) or (p.first()=="methods" and lower(number-text(x.body)) in ("methods","materials & methods","materials and methods","experimental design")))}else{none}
    let explicit=nodes.map(idx).filter(v=>v!=none)
    let done=()
    let in-methods=false
    let ai-done=false
    let ai()={field([Ethics approval:],safe("ethics"));field([Patient consent:],safe("consent"))}
    let emit(i,head:false)=if has(s(parts.at(i).first())){if head{heading(parts.at(i).last())};s(parts.at(i).first());parbreak()}
    for x in nodes{
      let i=idx(x)
      if x.func()==heading and x.depth==1 and in-methods{
        if not ai-done{ai();ai-done=true};in-methods=false
      }
      if i!=none{
        for j in range(i){if j not in explicit and j not in done{
          if j==1 and ("ethics","consent").any(k=>has(safe(k))) and not ai-done{heading(parts.at(1).last());emit(j);ai();ai-done=true}else{emit(j,head:true)}
          done.push(j)
        }}
        x
        if i not in done{emit(i);done.push(i)}
        if i==1{in-methods=true}
      }else{x}
    }
    if in-methods and not ai-done{ai();ai-done=true}
    for i in range(parts.len()){if i not in done{
      if i==1 and ("ethics","consent").any(k=>has(safe(k))) and not ai-done{heading(parts.at(1).last());emit(i);ai();ai-done=true}else{emit(i,head:true)}
    }}
    if not ai-done{ai()}

  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jtt-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #[is not accepted in letters. The complete manuscript retains it.]])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jtt-art> #if not only and markers{[Unnumbered table is not accepted in letters. The complete manuscript retains it.]}])
    if only{
      set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jtt-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<jtt-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jtt-note").update(0)
      {
        show footnote:f=>{counter("jtt-note").step();context{let idx=counter("jtt-note").get().first()-1;let n=range(calc.floor(idx/4)+1).map(_=>("†","‡","§","¶").at(calc.rem(idx,4))).join();[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<jtt-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<jtt-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}
      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first()))#n])
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    s("appendix")
  }
  let supp()={
    title()
    part("supplementary",[Supporting Information])
    if mode=="supplement"{refs()}
  }
  if mode=="figures"{capture({clean-body();s("tables");s("figures")},only:true);replay(image,graphics:true)}
  else if mode=="tables"{capture({clean-body();s("tables");s("figures")},only:true);replay(table)}
  else if mode=="appendix"{title();appendices();refs()}
  else if mode=="supplement"{supp()}
  else if mode=="title"{details()}
  else if mode=="pls"{pls()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);field([Third-party assistance:],s("third-party-assistance"));field([Third-party submission:],s("third-party-submission"))}}
  else{
    if named{details();if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}}else{title()}
    abstract()
    clean-body();s("tables");s("figures")
    if not named{field([AI disclosure:],safe("ai-disclosure"))};declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if has(s("figure-legends")){part("figure-legends",[Figure legends])}
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    if mode=="complete"{
      pls()
      if has(s("supplementary")){pagebreak(weak:true);supp()}
      if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
    }else{
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
