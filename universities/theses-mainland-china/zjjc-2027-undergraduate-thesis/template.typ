#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let school=[吉首大学张家界学院]
  let paper=(paper:"a4",margin:(left:25mm,right:25mm,top:30mm,bottom:25mm))
  let pb()=pagebreak(weak:true)
  let tx(c,size:12pt,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let hide(k)=if blind{""}else{g(k)}
  set document(title:meta.title,author:names)
  set text(size:12pt,font:cw,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:2em,all:true))
  page(..paper,header:none,footer:none,{
    set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
    align(center,{
      image("zjjc-2027-wordmark.png",alt:"吉首大学张家界学院校名",width:124mm)
      v(14mm);tx([毕业论文（设计）],size:26pt,font:ch,weight:"bold")
      v(18mm)
      let row(a,b)=(align(center,tx(a,size:16pt,font:ch,weight:"bold")),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(b,size:16pt,font:ch,weight:"bold"))))
      grid(columns:(39mm,1fr),column-gutter:5mm,row-gutter:11pt,align:left+bottom,
        ..(([题　目],meta.title),([学生姓名],name),([学　号],hide("student_id")),([学　院],hide("college")),([专　业],g("major")),([指导教师],hide("supervisor")),([职　称],hide("supervisor_title")),([完成时间],g("date"))).map(((a,b))=>row(a,b)).flatten())
      v(1fr);tx([#school#[]教务处制],size:16pt,font:ch,weight:"bold");v(8mm)
    })
  })
  let hdr=align(right,tx(emph([#school#[]本科毕业论文（设计）]),size:10.5pt))
  let folio(f)=context align(center,tx(counter(page).display(f),size:9pt,font:latin-serif))
  let phead=(header:hdr,header-ascent:10mm,footer-descent:5mm)
  let ht=heading.where(level:1)
  let hn(..args)={
    let n=args.pos()
    if n.len()==1{[第#numbering("1",n.first())章]}
    else if n.len()==4{[（#n.last()）]}
    else if n.len()==5{if n.last()<=20{str.from-unicode(9311+n.last())}else{str(n.last())}}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:hn)
  show heading: h=>context{
    let d=h.level
    let sz=(15pt,14pt,12pt,12pt,12pt).at(d - 1,default:12pt)
    let font=if d==4{zh-kai}else if d>=5{cw}else{ch}
    let prefix=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(justify:false,first-line-indent:0pt,leading:sz*.5,spacing:sz*.5)
    block(sticky:true,width:100%,above:0pt,below:if d==1{12pt}else{0pt},align(if d==1{center}else{left},tx(prefix+h.body,size:sz,font:font,weight:if d>=4 and d!=5{"regular"}else{"bold"})))
  }
  let abs-head(c,font:ch,listed:false)={
    show ht:set text(font:font,size:18pt,weight:"bold")
    show ht:it=>block(below:12pt,sticky:true,width:100%,align(center,tx(it.body,font:font,size:18pt,weight:"bold")))
    heading(c,numbering:none,outlined:listed)
  }
  {
    set page(..paper,..phead,numbering:"I",footer:folio("I"))
    counter(page).update(1)
    if has("abstract"){
      abs-head(meta.title);abs-head([摘　　要],listed:true);s("abstract")
      if meta.keywords_list.len()>0{v(15pt);[#tx([关键词：],font:ch,weight:"bold")#meta.keywords_list.join("；")]}
      pb()
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      if g("title_en")!=""{abs-head(g("title_en"),font:latin-serif)}
      abs-head([Abstract],font:latin-serif,listed:true);s("abstract-en")
      if meta.keywords_en_list.len()>0{v(15pt);[#strong[Keywords:] #meta.keywords_en_list.join(";")]}
      pb()
    }
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(t)=t.func()==heading and t.depth==1
  if nodes(s("body")).any(chapter){
    set page(..paper,..phead,footer:none)
    abs-head([目　　录],font:cw)
    show outline.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    outline(title:none,depth:3,indent:1.7em)
  }
  pb()
  set page(..paper,..phead,numbering:"1",footer:folio("1"))
  counter(page).update(1)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:cw,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:2.25pt,spacing:2.25pt)
  show figure.caption:set text(font:ch,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let numbered(c,app:false)={
    let a=nodes(c)
    if app{
      let k=a.position(chapter)
      if k!=none{
        let last=a.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
        let at=if last!=none and a.at(last).func()==(context []).func(){last}else{k}
        a=a.slice(at,k)+(a.at(k),)+a.slice(0,at)+a.slice(k+1)
      }
    }
    let starts=a.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
    if starts.len()==0{c;return}
    if starts.first()>0{a.slice(0,starts.first()).join()}
    for (i,j) in starts.enumerate(){
      pb()
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      let n(k)=numbering(if app{"A-1"}else{"1-1"},i + 1,k)
      set figure(numbering:n)
      set math.equation(numbering:k=>[(#n(k))])
      a.slice(j,starts.at(i+1,default:a.len())).join()
    }
  }
  let start(c)={pb();heading(c,numbering:none)}
  numbered(s("body"))
  if has("conclusion"){let section-content=s("conclusion")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pb();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    } else { start([结论]);s("conclusion") }}
  if has("bibliography") and s("bibliography") not in (none,[]){
    start([参考文献]);render-bib(s("bibliography"),size:12pt,leading:3pt,entry-spacing:3pt)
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
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  if has("appendix"){pagebreak(weak:true);render-appendix(s("appendix"))}
  if not blind and has("acknowledgements"){start([致谢]);s("acknowledgements")}
}
