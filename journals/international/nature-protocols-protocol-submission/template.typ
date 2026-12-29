#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_mode",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let names=authors.map(a=>a.name)
  let lead=8.7pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:11.7pt)
  set heading(numbering:none)
  show heading:set block(width:100%,above:17pt,below:lead,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set block(inset:(left:12pt))
  show footnote:f=>[(#f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  set table(align:(x,y)=>if x==0 and y>0{left+top}else{center+top},inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let field(label,x,level:1)=if has(x){
    heading(level:level,numbering:none,label)
    x
    parbreak()
  }
  let pair(label,x)=if has(x){[*#label:* #x];parbreak()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let title-page()={
    title()
    if named and names.len()>0{
      block(width:100%,below:8pt,authors.map(a=>{
        let markers=aff(a).map(u=>str(units.position(x=>x==u)+1))
        [#a.name#if markers.len()>0{super(markers.join(","))}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{
        let e=a.at("email",default:"")
        let oid=a.at("orcid",default:"")
        if has(e) or has(oid){[#a.name: #if has(e){link("mailto:"+e,e)}#if has(e) and has(oid){[; ]}#if has(oid){oid}];parbreak()}
      }
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      if equal.len()>1 and not has(s("equal-contribution")){[These authors contributed equally: #equal.map(a=>a.name).join(", ")];parbreak()}
      field([Equal contribution],s("equal-contribution"))
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()>0{pair([Correspondence],contacts.map(a=>a.name).join(", "))}
      pair([Telephone],g("telephone"))
      pair([Fax],g("fax"))
      pair([Correspondence address],g("correspondence_address"))
      field([Correspondence],s("correspondence"))
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
    parbreak()
  }
  let procedure(c)=if has(c){
    set enum(numbering:(..nums)=>{
      let ns=nums.pos()
      if ns.len()==1{strong(numbering("1.",ns.last()))}
      else if ns.len()==2{numbering("A)",ns.last())}
      else{numbering("i)",ns.last())}
    },full:true)
    let next=1
    for node in c.at("children",default:(c,)){
      if node.func()==enum.item{
        enum.item(next,node.body)
        next+=1
      }else{node}
    }
  }
  let section-content(k)={
    if k=="introduction"{
      s(k)
      field([Development of the protocol],s("development"),level:2)
      field([Overview of the procedure],s("overview"),level:2)
      field([Applications of the method],s("applications"),level:2)
      field([Comparison to other methods],s("comparison"),level:2)
      field([Experimental design],s("experimental-design"),level:2)
    }else if k=="materials"{
      s(k)
      field([REAGENTS],s("reagents"),level:2)
      field([EQUIPMENT],s("equipment"),level:2)
      field([REAGENT SETUP],s("reagent-setup"),level:2)
      field([EQUIPMENT SETUP],s("equipment-setup"),level:2)
    }else{s(k)}
  }
  let sections=(("introduction","Introduction"),("materials","Materials"),("procedure","Procedure"),("timing","Timing"),("troubleshooting","Troubleshooting"),("anticipated-results","Anticipated results"))
  let heading-key(h)={
    let n=lower(h.body.at("text",default:""))
    let p=sections.find(x=>lower(x.last())==n)
    if p!=none{p.first()}
  }
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let groups=()
  let h=none
  let chunk=()
  for node in nodes{
    if node.func()==heading and node.depth==1{
      if h!=none or chunk.len()>0{groups.push((h,chunk.join()))}
      h=node
      chunk=()
    }else{chunk.push(node)}
  }
  if h!=none or chunk.len()>0{groups.push((h,chunk.join()))}
  let body-has(k)=groups.any(x=>x.first()!=none and heading-key(x.first())==k)
  let emit(k,t)=if not body-has(k){
    let v=section-content(k)
    if has(v){heading(numbering:none,t);if k=="procedure"{procedure(v)}else{v};parbreak()}
  }
  let text-flow()={
    let emitted=()
    for (head,content) in groups{
      let k=if head!=none{heading-key(head)}
      if k!=none{
        let end=sections.position(x=>x.first()==k)
        for (prev,t) in sections.slice(0,end){
          if prev not in emitted{emit(prev,t);emitted.push(prev)}
        }
      }
      if head!=none{head}
      if k!=none and k not in emitted{
        let data=section-content(k)+content
        if k=="procedure"{procedure(data)}else{data}
        emitted.push(k)
      }else{content}
    }
    for (k,t) in sections{if k not in emitted{emit(k,t)}}
    field([Boxes],s("boxes"))
    if has(body) or has(s("procedure")) or has(priv("data-availability")){heading(numbering:none)[Data availability];priv("data-availability");parbreak()}
    field([Code availability],priv("code-availability"))
    if named{field([Acknowledgements],s("acknowledgements"))}
    if named{field([Funding],s("funding"))}
    if named and (has(body) or has(s("procedure")) or has(s("author-contributions"))){heading(numbering:none)[Author contributions];s("author-contributions");parbreak()}
    if has(body) or has(s("procedure")) or has(priv("competing-interests")) or g("conflict_status")=="none"{
      heading(numbering:none)[Competing interests]
      if has(priv("competing-interests")){priv("competing-interests")}
      else if g("conflict_status")=="none"{[The authors declare no competing interests.]}
      parbreak()
    }
    s("tables")
    s("figures")
  }
  let combined()={field([Abstract],s("abstract"));text-flow()}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<nprot-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>art-data(f)
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<nprot-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      content
    }else{content}
  }
  let replay(kind,legends:false,art-only:false)=context{
    for (i,p) in query(<nprot-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and mode=="figures"{pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,sticky:kind==table,above:6pt,below:6pt,[*#p.supplement #p.n.* #p.title])}else{p.title}
      if kind==table{
        cap
        if has(p.translated){block(sticky:true,p.translated)}
        p.body
        if has(p.note){block(p.note)}
        p.footnotes
      }else{
        if not legends{
          if art-only and p.n!=none{block(width:100%,sticky:true,align(left,strong[#p.supplement #p.n]))}
          align(center,p.body)
        }
        if not art-only{
          cap
          if has(p.translated){block(sticky:has(p.note),p.translated)}
          if has(p.note){block(p.note)}
          p.footnotes
        }
      }
    }
  }
  let supplement(extended:false)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if extended{
      set figure(numbering:"1")
      show figure.where(kind:image):set figure(supplement:[Extended Data Figure])
      show figure.where(kind:table):set figure(supplement:[Extended Data Table])
      field([Extended Data],s("extended-data"))
    }else{
      set figure(numbering:"1")
      show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
      show figure.where(kind:table):set figure(supplement:[Supplementary Table])
      field([Supplementary Information],s("supplementary"))
      if has(s("appendix")){
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        field([Appendices],s("appendix"))
      }
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="extended-data"{title();supplement(extended:true);refs()}
  else if mode in ("figures","tables","legends"){
    capture(combined(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,legends:mode=="legends");if mode=="legends"{field([Additional figure legends],s("figure-legends"))}}
  }else{
    title-page()
    capture(combined())
    refs()
    field([Key references using this protocol],s("key-references"))
    field([Key data used in this protocol],s("key-data"))
    context if has(s("figure-legends")) or query(<nprot-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figure legends]}
    replay(image,legends:true)
    field([Additional figure legends],s("figure-legends"))
    field([Supplementary Information inventory],s("supplementary-inventory"))
    field([Extended Data legends],s("extended-data-legends"))
    context if query(<nprot-art>).any(m=>m.value.kind==table){heading(numbering:none)[Tables]}
    replay(table)
    if mode=="complete"{
      context if query(<nprot-art>).any(m=>m.value.kind==image){heading(numbering:none)[Figures]}
      replay(image,art-only:true)
      supplement(extended:true)
      supplement()
      if named{field([Cover letter],s("cover-letter"))}
    }
  }
}
