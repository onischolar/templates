#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=m("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let short(v,n)={
    if v.clusters().len() <= n{v}else{
      let words=()
      for word in str(v).split(" "){
        if (words+(word,)).join(" ").clusters().len() < n{words.push(word)}else{break}
      }
      if words.len()>0{words.join(" ")+"…"}else{v.clusters().slice(0,n - 1).join("")+"…"}
    }
  }
  let rt=short(if has(m("short_title")){m("short_title")}else{meta.title},100)
  let ra=if not named or authors.len()==0{""}else{short(if has(m("short_authors")){m("short_authors")}else{authors.first().name+if authors.len()>1{" et al."}else{""}},55)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:192mm,height:262mm,margin:(x:13.7mm,y:19mm),
    header:context if counter(page).get().first()>1{pdf.artifact(align(center,text(size:9pt,rt)))},
    footer:context pdf.artifact({
      line(length:100%,stroke:.2pt)
      grid(columns:(1fr,auto),gutter:8pt,text(size:9pt,[#if ra!=""{[#ra: ]}#emph[Preprint submitted to Elsevier]]),text(size:10pt,[Page #counter(page).display() of #counter(page).final().first()]))
    }))
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:15pt,justify:true)
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())})
  show heading:set block(width:100%,above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set align(left)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  let field(t,v)=if has(v){heading(numbering:none,t);v;parbreak()}
  let title()={
    set par(first-line-indent:0pt,justify:false)
    if mode in ("main","complete"){v(30pt)}
    if has(meta.title){block(width:100%,below:9pt,sticky:true,text(size:17.28pt,meta.title))}
    if named and authors.len()>0{
      let us(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let units=authors.map(us).flatten().dedup()
      let correspond=authors.filter(a=>a.at("corresponding",default:false))
      if correspond.len()==0{let a=authors.find(a=>has(a.at("email",default:"")));if a!=none{correspond=(a,)}}
      let current=authors.filter(a=>has(a.at("present_address",default:"")) and a.present_address not in us(a))
      block(width:100%,text(size:12pt,authors.map(a=>{
        let marks=us(a).map(u=>numbering("a",units.position(x=>x==u)+1))
        if correspond.contains(a){marks.push("*")}
        let n=current.position(x=>x==a)
        [#a.name#super(marks.join(","))#if n!=none{if marks.len()>0{super(",")};footnote(numbering:_=>str(n+1),[Present address: #a.present_address])}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(text(size:8pt,style:"italic",[#super(numbering("a",i+1)) #u]))}
      for a in correspond{if has(a.at("email",default:"")){block(text(size:8pt,[Corresponding author: #a.name, #a.email]))}}
      if has(m("corresponding_address")){block(text(size:8pt,m("corresponding_address")))}
      for a in authors{if has(a.at("note",default:"")){block(text(size:8pt,[#a.name: #a.note]))}}
      v(9pt)
    }
  }
  let abstract-panel()={
    if has(s("abstract")) or meta.keywords_list.len()>0 or has(m("msc_primary")) or has(m("msc_secondary")){
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      let hr=line(length:100%,stroke:.2pt)
      let label(t)=block(width:100%,below:4pt,text(size:10pt,tracking:.10em,t))
      hr
      v(6pt)
      grid(columns:(25%,65%),gutter:10%,align:left+top,
        {label([ARTICLE INFO]);hr
          set text(size:8pt)
          if has(m("msc_primary")) or has(m("msc_secondary")){emph[AMS 2020 subject classifications];parbreak()
            if has(m("msc_primary")){[Primary #m("msc_primary")];parbreak()}
            if has(m("msc_secondary")){[Secondary #m("msc_secondary")];parbreak()}
          }
          if meta.keywords_list.len()>0{emph[Keywords:];parbreak()
            for k in meta.keywords_list.sorted(key:k=>lower(k)){block(k)}
          }
        },
        {label([ABSTRACT]);hr
          set text(size:8pt);set par(justify:true,leading:2pt)
          s("abstract")
        })
      v(5pt)
      hr
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      for k in (table,image){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Technical details]}
    a
  }
  let highlights()=if has(s("highlights")){
    heading(numbering:none)[Highlights]
    let h=s("highlights")
    let items=h.at("children",default:(h,))
    if items.any(x=>x.func()==list.item){h}else{
      let ps=items.split(parbreak()).map(a=>a.join()).filter(has)
      list(..ps)
    }
  }
  if mode=="highlights"{set page(header:none,footer:none);title();highlights()}
  else if mode=="supplement"{set page(header:none,footer:none);title();field([Supplementary material],s("supplement"));refs()}
  else if mode=="figures"{
    set page(header:none,footer:none)
    let collect(content)={
      show figure.where(kind:image):f=>context{
        let p=oni-parts(f)
        if p!=none{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,footnotes:p.footnotes))<jmva-art>])
        }
      }
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jmva-hidden-note>])}
      pdf.artifact(content)
    }
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<jmva-hidden-note>).any(m=>m.value==e.note.location()){e}
    collect({s("body");s("figures");s("tables");appendix()})
    context for (i,p) in query(<jmva-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,p.body)
      block(width:100%,sticky:true,[#if p.n!=none{[*Fig. #p.n:* ]}#p.title])
      p.note;p.footnotes
    }
  }else{
    title();abstract-panel()
    counter(footnote).update(0)
    s("body");s("figures");s("tables")
    if named{field([Acknowledgments],s("acknowledgements"));field([Funding],s("funding"));field([CRediT authorship contribution statement],s("author-contributions"))}
    field([Declaration of competing interest],safe("competing-interests"))
    field([Data availability],safe("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies],safe("ai-declaration"))
    refs();appendix()
    if mode=="complete"{highlights();field([Supplementary material],s("supplement"))}
    else if has(s("supplement")){[Supplementary material is supplied separately.]}
    if mode=="main" and has(s("highlights")){parbreak();[Highlights are supplied separately.]}
  }
}
