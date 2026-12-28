#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=12pt
 let font=(..latin-serif,..zh-serif)
 let gtext(t,s,f,weight:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:weight,t)
 let lab(t)=text(font:zh-sans,weight:"bold",t)
 let lline(t,s,ff,above:0pt,below:0pt,weight:"regular")=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  gtext(t,s,ff,weight:weight)
 })
 let exact(a)=a.affiliation_list.map(x=>x.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let us=raw.map(x=>x.name).filter(p).dedup()
 let n(u)=str(us.position(x=>x==u)+1)
 let tr(u)={
  let q=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if q!=none{q.name_en}
 }
 let authors(en:false)={
  let xx=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=xx.map(exact).flatten().dedup()
  let shown=if en{us.filter(u=>u in used and p(tr(u)))}else{us}
  let face=if en{latin-serif}else{zh-kai}
  if xx.len()>0{
   let names=xx.map(x=>{
    let nums=exact(x).filter(u=>u in shown)
    let indices=if us.len()>1{nums.map(n)}else{()}
    let mark=(indices+if x.name==f("corresponding"){("*",)}else{()}).join(",")
    [#if en{x.name_en}else{x.name}#if p(mark){super(mark)}]
   }).join(if en{", "}else{"，"})
   lline(names,14pt,face,above:8pt,below:13pt)
  }
  for u in shown{
   let line=[#if us.len()>1{n(u)+". "}#if en{tr(u)}else{u}]
   lline(line,10.5pt,if en{latin-serif}else{font},below:4.5pt)
  }
 }
 let ecaps=(:)
 if p(f("captions_en")){
  for ln in f("captions_en").split("\n"){
   let q=ln.split("=")
   if q.len()>1 and p(q.first()){ecaps.insert(q.first(),q.slice(1).join("="))}
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 let head={
  set par.line(numbering:none)
  set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  align(center,{gtext([环 境 工 程 学 报],14pt,zh-sans);linebreak();gtext([Chinese Journal of Environmental Engineering],10.5pt,latin-serif)})
 }
 let folio=context{
  set par.line(numbering:none)
  align(center,gtext([#text(size:12pt,weight:"bold",counter(page).display("1"))#h(3pt)/#h(3pt)#text(size:12pt,weight:"bold",str(counter(page).final().first()))],9pt,latin-serif))
 }
 set page(paper:"a4",margin:(x:54pt,top:76.25pt,bottom:76.5pt),header-ascent:8.5pt,footer-descent:5pt,header:head,footer:folio,numbering:none)
 set text(font:font,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 set par.line(numbering:n=>text(font:latin-serif,size:10pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:14pt)
 set heading(numbering:"1.1.1")
 show heading:x=>context{
  let size=if x.level==1{14pt}else{10.5pt}
  block(sticky:true,above:if x.level==1{7pt}else{5pt},below:5pt,{
   set par(first-line-indent:0pt,justify:false)
   gtext([#if x.numbering!=none{counter(heading).display(x.numbering)}#h(.8em)#x.body],size,zh-sans,weight:if x.level <= 2{"bold"}else{"regular"})
  })
 }
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:30%,stroke:.4pt),clearance:5pt,gap:4pt)
 show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par.line(numbering:none)
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:x=>context {
  let idx=if x.numbering!=none {numbering(x.numbering,..x.counter.get())}else{""}
  let tab=x.kind==table
  let k=(if tab{"表"}else{"图"})+str(idx)
  let t=ecaps.at(k,default:none)
  block(width:100%,sticky:tab,above:5pt,below:5pt,{
   set par.line(numbering:none)
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   align(center,{
    gtext([#k#h(.65em)#x.body],9pt,zh-sans,weight:"bold")
    if p(t){linebreak();gtext([#if tab{[Table]}else{[Fig.]}#h(.4em)#idx#h(.65em)#t],9pt,latin-serif)}
   })
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par.line(numbering:none)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let field(label,v,size:9pt,english:false)=if p(v){
  set text(font:if english{latin-serif}else{font},size:size,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:if size==7.5pt{14.95pt}else{8pt},spacing:if size==7.5pt{14.95pt}else{8pt})
  par([#if english{strong(label)}else{lab(label)}#h(.65em)#v])
 }
 v(4.65pt)
 lline(meta.title,22pt,zh-sans,below:20pt,weight:"bold")
 authors()
 if not meta.is_blind{
  field([第一作者：],f("first_bio"),size:7.5pt)
  field(text("*通信作者："),f("corr_bio"),size:7.5pt)
  field([基金项目：],f("funding"),size:7.5pt)
 }
 field([中图分类号],f("clc"),size:7.5pt)
 v(7pt)
 let parts=((([【目的】]),f("aim")),(([【方法】]),f("method")),(([【结果】]),f("result")),(([【结论】]),f("conclusion")))
 let alternate=parts.filter(q=>p(q.last())).map(q=>[#q.first()#q.last()]).join(h(.6em))
 field([摘　要],if p(s("abstract")){s("abstract")}else{alternate})
 if meta.keywords_list.len()>0{field([关键词],meta.keywords_list.join("；"))}
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  pagebreak(weak:true)
  if p(f("title_en")){lline(f("title_en"),16pt,latin-serif,above:0pt,below:9pt,weight:"bold")}
  authors(en:true)
  if not meta.is_blind{field(text("*Corresponding author, E-mail:"),f("corr_email"),english:true)}
  field([Abstract],s("abstract-en"),english:true)
  if meta.keywords_en_list.len()>0{field([Keywords],meta.keywords_en_list.join("; "),english:true)}
  if p(s("body")){pagebreak(weak:true)}
 }
 v(4pt)
 s("body")
 if p(s("appendix")){{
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
 if not meta.is_blind and p(s("acknowledgements")){field([致谢：],s("acknowledgements"))}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  lline([参 考 文 献],10.5pt,zh-sans,above:8pt,below:5pt,weight:"bold")
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,hanging-indent:17pt,leading:6pt,entry-spacing:6pt)
 }
}
