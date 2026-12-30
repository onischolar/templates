#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let roman=("Latin Modern Roman",)+latin-serif
  let sans=("Latin Modern Sans",)+latin-sans
  let aff(u)=u.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.name}).filter(has).dedup()
  let units=a.map(aff).flatten().dedup()
  let title=meta.title
  let short=if has(g("short_title")){g("short_title")}else{title}
  let auth=if named and has(g("short_author")){g("short_author")}else if a.len()==1{a.first().name}else if a.len()>1{a.first().name+" et al."}else{""}
  set document(title:title,author:a.map(x=>x.name))
  set page(width:210mm,height:280mm,margin:(inside:18mm,outside:37mm,top:23mm,bottom:26mm),header:context{
    let p=counter(page).get().first()
    set text(font:sans,size:8pt)
    if p==1{align(right,[Journal of Numerical Mathematics])}
    else if calc.even(p){grid(columns:(auto,1fr),column-gutter:8pt,align:(left,left),str(p),if named{[#auth, #short]}else{short})}
    else{grid(columns:(1fr,auto),column-gutter:8pt,align:(right,right),if named{[#auth, #short]}else{short},str(p))}
  },header-ascent:25%)
  set text(font:roman,size:9.5pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3.5pt,spacing:2pt,first-line-indent:(amount:17pt,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n)}else{none})
  show heading:set text(font:sans,size:9.5pt,weight:"bold")
  show heading.where(level:1):set text(size:15pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:0pt)
  set figure(gap:11pt,numbering:"1")
  
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.where(kind:table):set figure(gap:4pt,supplement:[Tab.])
  show figure.caption:set text(font:sans,size:8pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:3pt,y:3pt))
  show table:set text(size:8pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:0pt)}else{s("bib_manual")}
  }
  let sup=(s("supplementary"),s("supplement")).filter(has).join([#parbreak()])

  let front()={
    if a.len()>0{block(below:8pt,text(font:sans,size:12pt,a.map(u=>[#u.name#if u.at("corresponding",default:false){super("*")}]).join(", ",last:" and ")))}
    block(below:18pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:5pt)
      text(font:sans,size:22pt,weight:"bold",title)
      if named and has(s("title-note")){footnote(numbering:n=>"",s("title-note"))}
    })
    if named and has(s("dedication")){align(center,emph(s("dedication")));parbreak()}
    counter(footnote).update(0)
    if has(s("abstract")) or meta.keywords_list.len()>0 or has(g("msc")){
      block(above:8pt,below:14pt,{
        set par(first-line-indent:0pt,leading:3.5pt,spacing:7pt)
        if has(s("abstract")){[#text(font:sans,weight:"bold")[Abstract:] #s("abstract")];parbreak()}
        if has(g("msc")){[#text(font:sans,weight:"bold")[MSC:] #g("msc")];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:sans,weight:"bold")[Keywords:] #meta.keywords_list.join(", ").]}
      })
    }
  }
  let addresses()=if named{
    for u in a{
      block(above:8pt,below:3pt,{
        set text(size:8pt)
        set par(first-line-indent:0pt,spacing:2pt,leading:2pt)
        strong(u.name)
        for p in aff(u){parbreak();p}
        for (k,label) in (("email","Email"),("address","Postal address"),("present_address","Current address"),("orcid","ORCID"),("note","Author note")){
          let v=u.at(k,default:"")
          if has(v) and v not in aff(u){parbreak();[#label: #v]}
        }
        if u.at("corresponding",default:false){parbreak();[Corresponding author]}
      })
    }
    section("author-note","Author note")
    section("present-address","Current address")
  }
  let hidden=mode=="figures"
  show footnote.entry:it=>if hidden{[]}else{it}
  set footnote.entry(separator:none) if hidden
  let collect(f)=context{
    let p=oni-parts(f)
    let item=(kind:f.kind,origin:f.location(),n:counter(figure.where(kind:f.kind)).at(f.location()).first(),body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes})
    pdf.artifact([#metadata(item)<jnma-art>])
    if not hidden{block(width:100%,above:5pt,below:5pt,[#if f.kind==image{[Insert Figure #item.n here (artwork supplied separately).]}else{[Insert Table #item.n here (see tables after references).]}])}
  }
  let bare(t)=if not hidden{
    pdf.artifact([#metadata((kind:table,origin:none,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jnma-art>])
    pdf.artifact(block(width:100%,above:5pt,below:5pt,[Uncaptioned table supplied after references.]))
  }
  let target(k,n)=label("jnma-"+(if k==image{"image"}else{"table"})+"-"+str(n))
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and query(<jnma-art>).any(x=>x.value.origin==e.location()){
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      if not hidden{link(target(e.kind,n),[#if r.supplement==auto{e.supplement}else{r.supplement} #numbering(e.numbering,n)])}else{r}
    }else{r}
  }
  let replay(k)=context{
    show footnote:f=>if hidden{[ (Note: #f.body)]}else{f}
    let items=query(<jnma-art>).map(x=>x.value).filter(x=>x.kind==k)
    if items.len()>0 and not hidden{if k==table{pagebreak(weak:true)};heading(numbering:none,if k==image{[Figure captions]}else{[Tables]})}
    for (i,item) in items.enumerate(){
      if k==table and i>0{pagebreak(weak:true)}
      if not hidden and item.n!=none{[#metadata(none)#target(k,item.n)]}
      if k==image and hidden{align(center,item.body)}
      if item.title!=none{block(width:100%,above:4pt,below:4pt,sticky:k==table,text(font:sans,size:8pt,[#strong(if k==image{[Figure]}else{[Tab.]}) #item.n: #item.title]))}
      if k==table{item.body}
      if item.translated!=none{item.translated}
      if item.note!=none{item.note}
      if item.footnotes!=none{item.footnotes}
      parbreak()
    }
    if k==image{section("figure-legends","Figure legends")}
  }
  let body-content()={
    s("body")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,above:14pt,below:8pt,sticky:true,strong([Appendix #numbering("A",counter(heading).get().first()). #h.body]))
      if not s("appendix").at("children",default:(s("appendix"),)).any(n=>n.func()==heading and n.depth==1){heading[Appendix]}
      s("appendix")
    }
    s("figures")
    s("tables")
  }
  let capture()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if not hidden or f.kind==image{collect(f)}
    show table:bare
    if hidden{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:_=>[]
      show footnote.entry:_=>[]
      set footnote.entry(separator:none)
      pdf.artifact({s("abstract");body-content()})
    }else{body-content()}
  }
  if mode=="supplement"{
    heading(numbering:none)[Supplementary Material]
    text(size:14pt,title);parbreak()
    if named and a.len()>0{a.map(u=>u.name).join(", ");parbreak()}
    if has(sup){sup}
    refs()
    return
  }
  if hidden{heading(numbering:none)[Figures];text(size:12pt,title);parbreak();capture();replay(image);return}
  if mode=="main"{show figure.where(kind:image).or(figure.where(kind:table)):collect;show table:bare;front()}else{front()}
  if mode=="main"{capture()}else{body-content();section("figure-legends","Figure legends")}
  if named{
    section("acknowledgements","Acknowledgments")
    section("funding","Funding")
    section("author-contributions","Author contributions")
  }
  section(if named{"competing-interests"}else{"competing-interests-blind"},"Competing interests")
  section(if named{"ai-declaration"}else{"ai-declaration-blind"},"Statement on AI use")
  section("supplementary-material","Supplementary material")
  if has(sup){if mode=="complete"{heading(numbering:none)[Supplementary material];sup}else{[Supplementary material is supplied separately.];parbreak()}}
  refs()
  if mode=="main"{replay(image);replay(table)}
  addresses()
}
