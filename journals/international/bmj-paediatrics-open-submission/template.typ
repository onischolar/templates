#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let mode=m("document_part",d:"complete")
  let kind=m("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(first-line-indent:0pt,leading:15.6pt,spacing:18pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:22pt,below:15.6pt)
  show heading.where(level:1):h=>{show text:upper;h}
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:6pt,spacing:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:6pt,spacing:6pt)
  show footnote.entry:set par(leading:6pt,spacing:6pt)
  let field(label,k,level:1)=if has(s(k)){heading(level:level,numbering:none,label);s(k);parbreak()}
  let safe(label,k,level:1)=if named and has(s(k)){field(label,k,level:level)}else{field(label,k+"-blind",level:level)}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named{
      if authors.len()>0{
        block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in corr{block(width:100%,[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}])}
    }
    if has(m("word_count")){block([*Word count:* #m("word_count")])}
  }
  let abstract()={
    let research=((("abstract-background","abstract-introduction"),"Background"),(("abstract-objective",),"Objective"),(("abstract-methods","abstract-methods-and-analysis"),"Methods"),(("abstract-design",),"Design"),(("abstract-setting",),"Setting"),(("abstract-participants",),"Participants"),(("abstract-interventions",),"Interventions"),(("abstract-outcomes",),"Main outcome measures"),(("abstract-results",),"Results"),(("abstract-conclusions",),"Conclusions"),(("abstract-ethics",),"Ethics and dissemination"),(("abstract-registration",),"Trial registration"))
    let protocol=((("abstract-introduction","abstract-background"),"Introduction"),(("abstract-methods-and-analysis","abstract-methods"),"Methods and analysis"),(("abstract-ethics",),"Ethics and dissemination"),(("abstract-registration",),"Registration"),(("abstract-objective",),"Objective"),(("abstract-design",),"Design"),(("abstract-setting",),"Setting"),(("abstract-participants",),"Participants"),(("abstract-interventions",),"Interventions"),(("abstract-outcomes",),"Main outcome measures"),(("abstract-results",),"Results"),(("abstract-conclusions",),"Conclusions"))
    let pairs=if kind=="protocol"{protocol}else{research}
    if has(s("abstract")) or pairs.any(p=>p.first().any(k=>has(s(k)))){
      heading[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (keys,label) in pairs{let vals=keys.map(s).filter(has);if vals.len()>0{block(width:100%,[#strong(label): #vals.join([ ])])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let keybox()={
    if kind=="review"{
      heading[Key messages]
      if has(s("key-messages")){s("key-messages")}
      for (label,k) in (([What is already known on this topic],"key-known"),([What this study adds],"key-adds"),([How this study might affect research, practice or policy],"key-implications")){if has(s(k)){block([#strong(label): #s(k)])}}
    }else{
      for (label,k) in (([What is already known on this topic],"key-known"),(if kind=="protocol"{[What this study hopes to add]}else{[What this study adds]},"key-adds"),([How this study might affect research, practice or policy],"key-implications")){
        block(width:100%,above:8pt,below:6pt,sticky:true,strong(label))
        if has(s(k)){s(k);parbreak()}
      }
      if has(s("key-messages")){s("key-messages");parbreak()}
    }
  }
  let ppi()=safe([Patient and public involvement],"patient-public-involvement",level:2)
  let body()={
    field([Introduction],"introduction")
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and methods],[Materials and Methods],[Methods and analysis]))
    let boundary=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    if mi==none and has(s("methods")){heading(if kind=="protocol"{[Methods and analysis]}else{[Methods]});s("methods");ppi()}
    else if mi==none and (has(s("patient-public-involvement")) or has(s("patient-public-involvement-blind"))){heading(if kind=="protocol"{[Methods and analysis]}else{[Methods]});ppi()}
    for (i,e) in items.enumerate(){
      if boundary!=none and i==boundary{ppi()}
      e
      if mi!=none and i==mi and has(s("methods")){s("methods")}
    }
    if mi!=none and boundary==none{ppi()}
    field([Results],"results")
    field([Discussion],"discussion")
    safe([Ethics and dissemination],"dissemination")
  }
  let paragraphs(c,art:false)=if c==none{()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<table-position>])}#f]
    c
    parbreak()
  }
  let place-tables(c)=context {
    let chunks=if has(s("tables")) {paragraphs(s("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))} else {()}
    let labels=query(<table-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n)])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:15.6pt,entry-spacing:15.6pt)
  }
  let declarations()={
    if named{field([Contributors],"author-contributions");field([Acknowledgments],"acknowledgements")}
    safe([Funding],"funding")
    safe([Competing interests],"competing-interests")
    safe([Patient consent for publication],"consent-publication")
    safe([Ethics approval],"ethics")
    safe([Data availability statement],"data-availability")
    safe([AI disclosure],"ai-declaration")
  }
  let main-displays(c)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((n:n,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<bmj-legend>])
      if n!=none{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately.])}
    }
    c
  }
  let end-legends()=context{
    let items=query(<bmj-legend>)
    if items.len()>0 or has(s("figure-legends")){
      heading[Figure legends]
      for r in items.map(m=>m.value){
        block(width:100%,above:6pt,below:6pt,[#if r.n!=none{strong[Figure #r.n.]} #r.title])
        if has(r.translated){block(r.translated)}
        if has(r.note){block(r.note)}
        if has(r.footnotes){r.footnotes}
      }
      if has(s("figure-legends")){s("figure-legends")}
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("supplement")){s("supplement")}
  }
  if mode=="supplement"{title();heading[Supplementary material];appendices();supplement();refs()}
  else{
    title();abstract();keybox()
    if mode=="main"{main-displays({place-tables(body());s("figures")})}
    else{place-tables(body());s("figures")}
    declarations();refs()
    if mode=="main"{end-legends();if has(s("appendix")) or has(s("supplement")){block([Supplementary material is supplied separately.])}}else{field([Figure legends],"figure-legends");appendices();if has(s("supplement")){heading[Supplementary material];supplement()}}
  }
}
