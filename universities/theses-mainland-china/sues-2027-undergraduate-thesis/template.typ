#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let has(k)=slots.at(k,default:[])!=[]
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let bodyfont=(..zh-serif,..latin-serif)
  let sheet=(paper:"a4",margin:(top:28mm,bottom:17mm,left:34mm,right:20mm))
  let tx(x,n:12pt,f:bodyfont,b:false)=text(x,font:f,size:n,weight:if b{"bold"}else{"regular"})
  let head(x,f:zh-sans)=align(center,block(width:100%,above:0pt,below:18pt,sticky:true,tx(x,n:16pt,f:f,b:true)))
  let end()=pagebreak(weak:true)
  let hook(key)=if not blind and g(key)!=""{oni-embed-pdf-pages(g(key))}
  let hlabel=(..x)=>numbering("1.1",..x.pos())
  let folio=counter(page)
  set document(title:meta.title,author:names)
  set text(font:bodyfont,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:11.4pt,spacing:11.4pt)
  set page(..sheet,header:none,footer:none)
  if not blind{
    if g("cover_pdf")!=""{set page(paper:"a3",flipped:true);hook("cover_pdf")}
    else{
      page(paper:"a3",flipped:true,margin:0pt,header:none,footer:none,numbering:none,{
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
        grid(columns:(1fr,1fr),[],block(width:100%,height:100%,inset:(left:99.3pt,right:99pt,top:56.7pt),{
          image("wordmark.png",width:158pt)
          v(121pt);align(center,tx([本科生毕业设计（论文）],n:26pt,f:zh-sans))
          v(181pt)
          let keys=([题　　目],[学　　院],[专　　业],[学　　号],[姓　　名],[指导教师],[完成日期])
          let vals=(meta.title,g("college"),g("major"),g("student_id"),names.join("、"),g("advisor"),g("completion_date"))
          grid(columns:(74pt,240pt),column-gutter:6pt,row-gutter:0pt,align:(left+top,left+top),
           ..keys.zip(vals).enumerate().map(((i,(k,x)))=>(
             block(height:if i==0{79pt}else{39.6pt},tx(k,n:14pt,f:zh-sans)),
             if i==0{
               block(height:69pt,{block(width:100%,height:31pt,stroke:(bottom:.5pt),tx(x,n:14pt,f:zh-sans));v(0pt);block(width:100%,height:31pt,stroke:(bottom:.5pt),[])})
             }else{block(width:100%,height:23pt,stroke:(bottom:.5pt),tx(x,n:14pt,f:zh-sans))}
           )).flatten())
        }))
      })
    }
    hook("task_pdf")
    hook("authorization_pdf")
  }
  set heading(numbering:hlabel)
  show heading: it=>{
    let n=it.level
    let number=if it.numbering==none{[]}else{context[#counter(heading).display(it.numbering)#h(1em)]}
    let line=[#number#it.body]
    block(width:100%,above:if n==1{18pt}else{6pt},below:6pt,sticky:true,
      if it.numbering==none{align(center,tx(line,n:16pt,f:zh-sans,b:true))}
      else{tx(line,n:if n==1{14pt}else{12pt},b:true)})
  }
  let short=if g("short_title")==""{meta.title}else{g("short_title")}
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let reserve=if has-note(slots.body) or has-note(slots.at("appendix",default:none)){24pt}else{0pt}
  set page(..sheet,margin:sheet.margin+(bottom:17mm+reserve),header-ascent:4mm,footer-descent:-8.05pt+reserve,header:context {
    set par(first-line-indent:0pt)
    let stem=[上海工程技术大学毕业设计（论文）]
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:1.5pt),grid(columns:(230pt,1fr),align:(left+bottom,right+bottom),tx(stem,n:14pt),tx(short,n:9pt)))
  },footer:context align(center,tx(folio.display("1"),n:9pt,f:latin-serif)))
  folio.update(1)
  if (has("abstract") or has("abstract-en") or slots.body.has("children") and slots.body.children.any(x=>x.func()==heading)){
    head([目　录]);{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,it.fill) #it.page()]))
      outline(depth:3,title:none,indent:1em)
    };end()
  }
  folio.update(1)
  if has("abstract"){
    heading(numbering:none)[摘要]
    slots.abstract
    if meta.keywords_list.len()>0{v(18pt);block({set par(first-line-indent:0pt);[ #strong[关键词：]#meta.keywords_list.join("，")]})}
    end()
  }
  if has("abstract-en"){
    if g("title_en")!=""{head(g("title_en"),f:latin-serif)}
    heading(numbering:none)[ABSTRACT]
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(18pt);block({set par(first-line-indent:0pt);[#strong[Key words: ]#meta.keywords_en_list.join(", ")]})}
    end()
  }
  v(22pt)
  head(meta.title)
  if names.len()>0{v(12pt);align(center,[#tx(names.join("、"),f:zh-kai) #tx(g("student_id"),f:latin-serif)]);v(18pt)}
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  let chapter-number(n)=numbering("1.1",counter(heading).get().first(default:1),n)
  show pics: set figure(supplement:[图],numbering:chapter-number)
  show tabs: set figure(supplement:[表],numbering:chapter-number)
  show tabs: set figure.caption(position:top)
  show figure.caption: set text(font:bodyfont,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show table: set text(font:bodyfont,size:10.5pt)
  show table: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show tabs: f=>{
    show table: it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        table(columns:it.columns,align:center,stroke:none,inset:(x:3pt,y:4pt),
          table.hline(y:0,stroke:1.5pt),h,table.hline(y:1,stroke:.75pt),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show math.equation.where(block:true): set math.equation(numbering:n=>numbering("(1.1)",counter(heading).get().first(default:1),n))
  show heading.where(level:1): it=>{
    if it.numbering!=none{
      counter(pics).update(0)
      counter(tabs).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  slots.body
  if slots.bibliography not in (none,[]){
    end();heading(numbering:none)[参考文献];render-bib(slots.bibliography)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{
    end();render-appendix(slots.appendix,bare:{heading(numbering:none)[附　录]})
  }
}
