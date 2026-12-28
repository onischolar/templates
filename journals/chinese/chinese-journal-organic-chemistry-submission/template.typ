#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let si=meta.at("output_part",default:"article")=="supporting"
  let people=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let title-en=meta.at("title_en",default:"")
  let sans=zh-sans
  let serif=zh-serif
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:17mm,y:25mm),header:none,footer:if si{context align(center,[S#counter(page).display("1")])}else{none},numbering:none)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:10pt,below:6pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show link:l=>{show regex("\\S{39,}"):x=>x.text.clusters().chunks(11).map(v=>v.join()).join(sym.zws);l}
  let units(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let uni=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr(a)=a.at("corresponding",default:a.at("email",default:"")!="")
  let middle(x,size:12pt,face:serif,weight:"regular")=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,text(size:size,font:face,weight:weight,x))
  })
  let front-auth(en:false)={
    let nk=if en{"name_en"}else{"name"}
    let names=people.filter(a=>a.at(nk,default:"")!="")
    if names.len()>0{
      middle(names.map(a=>{
        let labels=units(a,"affiliation").dedup().map(u=>uni.position(q=>q==u)).filter(x=>x!=none).map(i=>numbering("a",i+1))
        let all=if uni.len()>1{labels}else{()}
        [#a.at(nk)#if corr(a) or all.len()>0{super([#all.join(",")#if corr(a){[\*]}])}]
      }).join(if en{"; "}else{"，"}),size:if en{11pt}else{13pt},face:if en{latin-serif}else{serif})
      let rows=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")}else{u}
        if e not in (none,""){[#if uni.len()>1{super(numbering("a",i+1))} #e]}
      }).filter(v=>v!=none)
      if rows.len()>0{v(3pt);middle(rows.join(linebreak()),size:10pt,face:if en{latin-serif}else{zh-kai})}
    }
  }
  let emails=people.filter(corr).map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
  let note=if meta.is_blind or si{()}else{(if emails.len()>0{[E-mail: #emails.join("; ")]}else{[]},s("funding"),s("funding-en")).filter(x=>x!=[])}
  if note.len()>0{
    place(bottom,float:true,clearance:6pt,block(width:100%,{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      line(length:35mm,stroke:.4pt);note.join(parbreak())
    }))
  }
  let ab(lead,body,en:false)=block(width:100%,above:5pt,below:5pt,{
    set text(font:if en{latin-serif}else{serif},size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    [#strong(lead)#body]
  })
  if si{middle([Supporting Information],size:16pt,face:latin-serif,weight:"bold");v(7pt)}
  middle(meta.title,size:19pt,face:sans,weight:"bold")
  front-auth()
  if not si{
    if s("abstract")!=[]{ab([摘要：],s("abstract"))}
    if meta.keywords_list.len()>0{ab([关键词：],meta.keywords_list.join("；"))}
  }
  if title-en!=""{v(6pt);middle(title-en,size:16pt,face:latin-serif,weight:"bold")}
  front-auth(en:true)
  if not si{
    if s("abstract-en")!=[]{ab([Abstract: ],s("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0{ab([Keywords: ],meta.keywords_en_list.join("; "),en:true)}
  }else if meta.at("supporting_toc",default:false){
    outline(title:[Contents],depth:3)
    pagebreak(weak:true)
  }
  let scheme=meta.at("scheme_ordinals",default:"").split(regex("\\s*[,，]\\s*")).filter(x=>x!="")
  let figs=figure.where(kind:image)
  let kind-at(loc)={
    let q=query(figs).filter(x=>x.numbering!=none)
    let i=q.position(x=>x.location()==loc)
    if i==none{return (false,0)}
    let marked(x)=str(x+1) in scheme
    let marked-kind=marked(i)
    (marked-kind,range(i+1).filter(x=>marked(x)==marked-kind).len())
  }
  let nlabel((marked-kind,k),en:false)=[#if marked-kind{if en{[Scheme]}else{[图式]}}else{if en{[Figure]}else{[图]}} #if si{[S]}#k]
  set math.equation(numbering:if si{"(S1)"}else{"(1)"},number-align:end,supplement:[式])
  show figure.where(kind:table):set figure(supplement:[表],numbering:if si{"S1"}else{"1"})
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show figure.where(kind:image):set figure(supplement:[图],numbering:if si{"S1"}else{"1"})
  let english-figures=meta.at("figure_titles_en",default:"").split("\n")
  let english-diagrams=meta.at("scheme_titles_en",default:"").split("\n")
  show figure.where(kind:image):f=>context{
    if scheme.len()>0 and f.numbering!=none{
      let key=kind-at(f.location())
      show figure.caption.where(position:bottom):c=>{
        let en=(if key.first(){english-diagrams}else{english-figures}).at(key.last()-1,default:"")
        block(width:100%,align(center,[#nlabel(key) #c.body#if en!=""{[#linebreak()#text(font:latin-serif)[#nlabel(key,en:true) #en]]}]))
      }
      f
    }else{
      show figure.caption.where(position:bottom):c=>{
        show block.where(above:.35em):x=>if x.body.func()==align{x}else{
          context align(center,text(font:latin-serif,size:9.5pt)[Figure #if c.numbering!=none{c.counter.display(c.numbering)} #x.body])
        }
        c
      }
      f
    }
  }
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind==image and e.numbering!=none and scheme.len()>0{link(e.location(),nlabel(kind-at(e.location())))}else{r}
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let english=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Table #f.caption.counter.display(f.caption.numbering) #it.body],size:9.5pt,face:latin-serif)
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(english,table.hline(stroke:.7pt),..hdr.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
      }else{t}
    }
    f
  }
  let parts(x)=x.at("children",default:(x,))
  let nodes=parts(slots.body)
  let x=nodes.position(n=>n.func()==heading and n.at("depth",default:1)==1)
  let h1(n)=n.func()==heading and n.at("depth",default:1)==1
  if x!=none and repr(nodes.at(x).body).match(regex("引言|前言|绪论"))!=none{
    let j=nodes.at(x).at("label",default:none)
    nodes.slice(0,x).join()
    if j!=none{{show heading:_=>none;labeled(heading(numbering:none,outlined:false,bookmarked:false,nodes.at(x).body),target:j)}}
    let rest=nodes.slice(x+1)
    let edge=rest.position(h1)
    let split=if edge==none{rest.len()}else{edge}
    for q in rest.slice(0,split){
      if q.func()==heading{
        let anchor=q.at("label",default:none)
        {show heading:h=>block(sticky:true,above:4pt,strong(h.body));labeled(heading(level:q.at("depth",default:1),numbering:none,outlined:false,bookmarked:false,q.body),target:anchor)}
      }else{q}
    }
    rest.slice(split).join()
  }else{slots.body}
  if s("appendix")!=[]{{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not meta.is_blind and not si and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if not si and s("supporting-note")!=[]{heading(numbering:none)[辅助材料 (Supporting Information)];s("supporting-note")}
  if slots.bibliography not in (none,[],[ ]){
    heading(numbering:none)[References]
    {set text(size:10pt);slots.at("bib_manual",default:none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,hanging-indent:6.3mm,leading:4pt,spacing:4pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if not si and (s("toc-graphic")!=[] or s("toc-text")!=[]){
    pagebreak(weak:true)
    middle([Graphical Abstract],size:15pt,face:latin-serif,weight:"bold")
    if title-en!=""{middle(title-en,size:14pt,face:latin-serif,weight:"bold")}
    if people.any(a=>a.at("name_en",default:"")!=""){
      middle(people.map(a=>a.at("name_en",default:"")).filter(x=>x!="").join("; "),face:latin-serif)
    }
    if s("toc-graphic")!=[]{show figure:f=>f.body;block(above:7pt,s("toc-graphic"))}
    if s("toc-text")!=[]{ab([],s("toc-text"),en:true)}
  }
}
