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
    if p==1{align(right,[])}
    else if calc.even(p){grid(columns:(auto,1fr),column-gutter:8pt,align:(left,left),str(p),if named{[#auth, #short]}else{short})}
    else{grid(columns:(1fr,auto),column-gutter:8pt,align:(right,right),if named{[#auth, #short]}else{short},str(p))}
  },header-ascent:25%)
  set text(font:roman,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3.5pt,spacing:2pt,first-line-indent:(amount:17pt,all:false))
  set heading(numbering:(..n)=>if n.pos().len()<=4{numbering("1.1",..n)}else{none})
  show heading:set text(font:sans,size:10pt,weight:"bold")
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
    let contact={
      for u in a{
        block([#strong(u.name) #if u.at("corresponding",default:false){[ (corresponding author)]}])
        for p in aff(u){block(p)}
        for (k,label) in (("email","Email"),("address","Postal address"),("present_address","Current address"),("orcid","ORCID"),("note","Author note")){
          let v=u.at(k,default:"")
          if has(v) and v not in aff(u){block([#label: #v])}
        }
      }
      s("author-note");s("present-address")
    }
    if has(contact){footnote(numbering:n=>[],contact)}
    counter(footnote).update(0)
    if has(s("abstract")) or meta.keywords_list.len()>0 or has(g("msc")){
      block(above:8pt,below:14pt,{
        set par(first-line-indent:0pt,leading:3.5pt,spacing:7pt)
        if has(s("abstract")){[#text(font:sans,weight:"bold")[Abstract:] #s("abstract")];parbreak()}
        if has(g("msc")){[#text(font:sans,weight:"bold")[MSC:] #g("msc")];parbreak()}
        if meta.keywords_list.len()>0{[#text(font:sans,weight:"bold")[Keywords:] #meta.keywords_list.join("; ").]}
      })
    }
  }
  let hidden=mode=="figures"
  show footnote.entry:it=>if hidden{[]}else{it}
  set footnote.entry(separator:none) if hidden
  let collect(f)=context{
    let p=oni-parts(f)
    let n=counter(figure.where(kind:image)).at(f.location()).first()
    let num=if f.numbering==none{str(n)}else{numbering(f.numbering,n)}
    let item=(origin:f.location(),n:num,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes})
    pdf.artifact([#metadata(item)<dgm-art>])
    if not hidden{block(width:100%,above:5pt,below:5pt,[Insert Figure #num here (artwork supplied separately).])}
  }
  let target(n)=label("dgm-"+str(n))
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind==image{
      let hit=query(<dgm-art>).find(x=>x.value.origin==e.location())
      if hit!=none and not hidden{link(target(hit.value.n),[#if r.supplement==auto{e.supplement}else{r.supplement} #hit.value.n])}else{r}
    }else{r}
  }
  let replay()=context{
    show footnote:f=>if hidden{[ (Note: #f.body)]}else{f}
    let items=query(<dgm-art>).map(x=>x.value)
    if items.len()>0 and not hidden{heading(numbering:none)[Figure captions]}
    for item in items{
      if not hidden{[#metadata(none)#target(item.n)]}
      if hidden{align(center,item.body)}
      if item.title!=none{block(width:100%,above:4pt,below:4pt,text(font:sans,size:9pt,[#strong[Figure #item.n:] #item.title]))}
      if item.translated!=none{item.translated}
      if item.note!=none{item.note}
      if item.footnotes!=none{item.footnotes}
      parbreak()
    }
    section("figure-legends","Figure legends")
  }
  let body-content()={
    s("body")
    s("figures");s("tables")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context block(width:100%,above:14pt,below:8pt,sticky:true,strong([Appendix #numbering("A",counter(heading).get().first()). #h.body]))
      let nodes=s("appendix").at("children",default:(s("appendix"),))
      let run=()
      let idx=0
      let emit(xs,i)=if xs.len()>0{
        let pre=numbering("A",calc.max(1,i))
        set figure(numbering:n=>pre+"."+str(n))
        xs.join()
      }
      for node in nodes{
        if node.func()==heading and node.depth==1{
          emit(run,idx);run=();idx+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          node
        }else{run.push(node)}
      }
      if idx==0{heading[Appendix]}
      emit(run,idx)
    }
  }
  let capture()={
    show figure.where(kind:image):collect
    if hidden{
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:_=>[]
      show footnote.entry:_=>[]
      set footnote.entry(separator:none)
      pdf.artifact({s("abstract");body-content()})
    }else{body-content()}
  }
  let auth-statement(k,label,required:false)={
    let v=if named{s(k)}else{s(k+"-blind")}
    if required or has(v){block(above:6pt,[#strong([#label:]) #if has(v){v}])}
  }
  let communication(k,label)={
    heading(numbering:none,label)
    text(weight:"bold",title);parbreak()
    if named{a.map(u=>u.name).join(", ");parbreak();s(k)}
  }
  if mode=="cover-letter"{communication("cover-letter",[Cover letter]);return}
  if mode=="response"{communication("response-to-reviewers",[Response to reviewers]);return}
  if mode=="declarations"{
    heading(numbering:none)[Ethical and legal declarations]
    text(weight:"bold",title);parbreak()
    if named{a.map(u=>u.name).join(", ");parbreak();auth-statement("funding",[Research funding]);auth-statement("author-contributions",[Author contributions],required:true)}
    auth-statement("competing-interests",[Conflict of interest],required:true)
    auth-statement("ai-declaration",[Statement on AI use])
    auth-statement("ethics-approval",[Ethical approval])
    auth-statement("informed-consent",[Informed consent])
    auth-statement("data-availability",[Data availability],required:true)
    return
  }
  if mode=="supplement"{
    heading(numbering:none)[Supplementary Material]
    text(size:14pt,title);parbreak()
    if named and a.len()>0{a.map(u=>u.name).join(", ");parbreak()}
    if has(sup){sup}
    refs()
    return
  }
  if hidden{heading(numbering:none)[Figures];text(size:12pt,title);parbreak();capture();replay();return}
  if mode=="revision"{show figure.where(kind:image):collect;front()}else{front()}
  if mode=="revision"{capture()}else{body-content();section("figure-legends","Figure legends")}
  if named{
    section("acknowledgements","Acknowledgments")
    auth-statement("funding",[Research funding])
    auth-statement("author-contributions",[Author contributions],required:true)
  }
  auth-statement("competing-interests",[Conflict of interest],required:true)
  auth-statement("ai-declaration",[Statement on AI use])
  auth-statement("ethics-approval",[Ethical approval])
  auth-statement("informed-consent",[Informed consent])
  auth-statement("data-availability",[Data availability],required:true)
  section("supplementary-material","Supplementary material")
  if has(sup){if mode=="complete"{heading(numbering:none)[Supplementary material];sup}else{[Supplementary material is supplied separately.];parbreak()}}
  refs()
  if mode=="revision"{replay()}
  for (k,label) in (("cover-letter",[Cover letter]),("response-to-reviewers",[Response to reviewers])){
    if named and has(s(k)){if mode=="complete"{pagebreak(weak:true);communication(k,label)}else{block([#label is supplied separately.])}}
  }
}
