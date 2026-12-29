#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode")
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Fig])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let field(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let pair(label,v)=if has(v){[*#label:* #v];parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let title-page()={
    if has(meta.title){block(width:100%,below:10pt,sticky:true,strong(text(size:14pt,meta.title)))}
    if named and authors.len()>0{authors.map(a=>a.name).join(", ");parbreak()}
    pair([Word count],g("word_count"))
  }
  let author-details()=if named and authors.len()>0{
    heading(numbering:none,[Author details])
    for a in authors{
      [#strong(a.name)#if units(a).len()>0{[, #units(a).join("; ")]}.]
      parbreak()
    }
    let contacts=authors.filter(a=>a.at("corresponding",default:false))
    let mail=if has(g("correspondence_email")){g("correspondence_email")}else{contacts.at(0,default:(:)).at("email",default:"")}
    if contacts.len()>0{pair([Correspondence],contacts.map(a=>a.name).join(", "))}
    pair([Email],mail)
    s("correspondence")
  }
  let abstracts()={
    let keys=(("abstract-background",[Background]),("abstract-aims",[Aims]),("abstract-methods",[Method]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or keys.any(x=>has(s(x.first()))){
      heading(numbering:none,[Abstract])
      s("abstract");parbreak()
      for (k,l) in keys{pair(l,s(k))}
    }
    pair([Trial registration number],s("trial-registration"))
    pair([Data set information],s("dataset-identifier"))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let method-extra()={
    if has(s("ethics")){heading(level:2,numbering:none)[Ethical considerations];s("ethics");parbreak()}
    if has(s("consent")){heading(level:2,numbering:none)[Consent];s("consent");parbreak()}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let keys=("introduction","methods","results","discussion")
    let titles=([Introduction],[Method],[Results],[Discussion])
    let matches(l,e)=e.func()==heading and e.depth==1 and (e.body==l or (l==[Method] and e.body in ([Methods],[Materials and Methods])) or (l in ([Results],[Discussion]) and e.body in ([Results and Discussion],[Results and discussion])))
    let idx=titles.map(l=>nodes.position(e=>matches(l,e)))
    let done=()
    let emit(i)=if has(s(keys.at(i))) or (i==1 and ("ethics","consent").any(k=>has(s(k)))){
      heading(numbering:none,titles.at(i))
      if i==1{method-extra()}
      s(keys.at(i));parbreak()
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let group=range(keys.len()).filter(i=>idx.at(i)==n and i not in done)
        if group.len()>0{
          for j in range(group.first()){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
          e
          for i in group{
            if i==1{method-extra()}
            s(keys.at(i));parbreak();done.push(i)
          }
        }else{e}
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
    if has(s("limitations")){heading(level:2,numbering:none)[Limitations];s("limitations");parbreak()}
    s("conclusion")
    s("tables");s("figures")
    field([Additional figure legends],s("figure-legends"))
  }
  let declarations()={
    let ai=priv("ai-declaration")
    let ai-value=if has(ai){ai}else if g("ai_status")=="none"{[Artificial Intelligence use: No artificial intelligence tools have been used in the research or writing process for this manuscript.]}
    if (named and has(s("acknowledgements"))) or has(ai-value){
      heading(numbering:none)[Acknowledgements]
      if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      ai-value;parbreak()
    }
    let f=priv("funding")
    field([Funding Statement],if has(f){f}else if g("funding_status")=="none"{[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.]})
    let c=priv("competing-interests")
    field([Declaration of Interest],if has(c){c}else if g("conflict_status")=="none"{[None]})
    if named{field([Author contributions],s("author-contributions"))}
    field([Data Availability],priv("data-availability"))
    field([Analytic Code Availability],priv("analytic-code-availability"))
    field([Research Material Availability],priv("research-material-availability"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")){
    heading(numbering:none)[Supplementary material]
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }
  if mode=="supplement"{strong(meta.title);parbreak();appendices();refs()}
  else{
    title-page()
    if has(s("abstract")) or ("abstract-background","abstract-aims","abstract-methods","abstract-results","abstract-conclusions","body","introduction").any(k=>has(s(k))){pagebreak(weak:true)}
    abstracts()
    sections()
    author-details()
    declarations()
    refs()
    if mode=="complete"{appendices()}
    else if has(s("appendix")){[Supplementary material is submitted separately.]}
  }
}
