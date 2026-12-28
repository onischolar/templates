#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let face=latin-serif.slice(0,-2)+zh-serif
  let serif=latin-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let mw=415.3pt
  let units(a,k)=a.affiliation_list.filter(u=>u.name!="").map(u=>if k=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let unique=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let address(a,i)=units(a,"affiliation_en").at(i,default:"")
  let marks(a)={
    let ns=units(a,"affiliation").dedup().map(u=>str(unique.position(v=>u==v)+1))
    if a.at("corresponding",default:false){ns.push("*")}
    if ns.len()>0{super(ns.join(","))}
  }
  let addresses(en)={
    let result=unique.enumerate().map(((i,u))=>{
      let t=if not en{u}else{people.map(a=>{
        let k=units(a,"affiliation").position(x=>x==u)
        if k==none{""}else{address(a,k)}
      }).find(item=>item!="")}
      if t not in ("",none){[#super(str(i + 1))#t]}
    }).filter(t=>t!=none)
    if result.len()>0{[(#result.join(if en{"; "}else{"；"}))]}
  }
  let run(c,fs:10.5pt,font:face,weight:"regular",style:"normal",pad-x:0pt,indent:0pt,lag:0pt)=if c!=[]{
    block(breakable:true,above:lag,width:100%,pad(x:pad-x,{
      set text(size:fs,font:font,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:31.2pt - fs,spacing:31.2pt - fs,justify:false)
      c
    }))
  }
  let middle(c,font:face,weight:"regular",fs:10.5pt,lead:4.5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(c,font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt))
  })
  let ink(c,english:false)=text(c,font:if english{serif}else{hei},weight:"bold")
  let field(label,k)=if g(k)!=""{[#ink(label)#g(k)]}
  let fund()=if not blind and g("funding")!=""{
    set text(font:face,size:7.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
    [#strong[基金项目：]#g("funding")]
  }
  let fh=measure(fund(),width:mw).height
  let first-foot=fh>0pt and fh < 70pt
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt+if first-foot{fh+8pt}else{0pt}),
    header:none,footer:context if here().page()==1 and first-foot{line(length:32mm,stroke:.4pt);v(3pt);fund()},footer-descent:20pt)
  set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:20.7pt,spacing:20.7pt)
  let named(en)={
    let k=if en{"name_en"}else{"name"}
    let ns=people.filter(a=>a.at(k,default:"")!="")
    let names=ns.map(a=>[#a.at(k)#marks(a)])
    let r=if en and names.len()>1{[#names.slice(0,-1).join(", "), and #names.last()]}else{names.join("，")}
    run(r,fs:if en{10.5pt}else{14pt},font:if en{serif}else{zh-fangsong},lag:7pt)
    run(addresses(en),fs:9pt,font:if en{serif}else{face},style:if en{"italic"}else{"normal"},lag:6pt)
  }
  run(text(meta.title),font:hei,fs:22pt)
  if people.len()>0{named(false)}
  if s("abstract")!=[]{run([#ink[摘　要：]#s("abstract")],fs:9pt,pad-x:21pt,indent:21pt,lag:13pt)}
  if meta.keywords_list.len()>0{run([#ink[关键词：]#meta.keywords_list.join("；")],fs:9pt,pad-x:21pt,indent:21pt,lag:10pt)}
  let codes=(field([中图分类号：],"clc"),field([文献标识码：],"doc_code"),field([文章编号：],"article_no")).filter(x=>x!=none)
  if codes.len()>0{run(codes.join([　]),fs:9pt,pad-x:21pt,indent:12pt,lag:10pt)}
  if g("title_en")!=""{run(g("title_en"),font:serif,weight:"bold",fs:14pt,lag:15pt)}
  if people.any(a=>a.at("name_en",default:"")!=""){named(true)}
  if s("abstract-en")!=[]{run([#ink([Abstract: ],english:true)#s("abstract-en")],font:serif,indent:21pt,lag:13pt)}
  if meta.keywords_en_list.len()>0{run([#ink([Key words: ],english:true)#meta.keywords_en_list.join("; ")],font:serif,indent:21pt,lag:11pt)}
  v(15.6pt)
  let items=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let h1=items.find(x=>x.func()==heading and x.depth==1)
  let intro=h1!=none and h1.body in ([引言],[绪论],[前言])
  set heading(numbering:(..a)=>{
    let ns=a.pos()
    let n=ns.first() - if intro{1}else{0}
    if n>0{numbering("1.1",n,..ns.slice(1))}
    else{[]}
  })
  show heading:it=>context{
    let d=it.level
    let num=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    set par(first-line-indent:0pt,leading:if d==1{17.2pt}else{20.7pt},spacing:20.7pt,justify:false)
    let line=if num!=[] and num!=none{[#num#h(.65em)#it.body]}else{it.body}
    block(sticky:true,above:if d==1{32.7pt}else if d==2{28.5pt}else{22pt},below:if d==1{23.9pt}else{24.7pt},
      text(line,size:if d==1{14pt}else{10.5pt},font:if d==1{face}else{hei},weight:if d==1{"regular"}else{"bold"}))
  }
  show regex("[!-~]{48,}"): t=>t.text.clusters().chunks(13).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure(gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:7.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:serif,size:7.5pt,weight:"bold")[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.25pt))
  show table:set text(font:face,size:7.5pt,top-edge:1em,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bil=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bil or it.body.func()==align{it}
    show table:t=>{

      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let token=("ahs-table",f.location())
        let first-page()={let hit=query(metadata).find(x=>x.value==token);if hit==none{here().page()}else{hit.location().page()}}
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context {
          metadata(token)
          let anchor=query(metadata).find(x=>x.value==token)
          if f.caption!=none and anchor!=none and here().page()>anchor.location().page(){
            block(inset:(bottom:5pt),middle([表 #numbering(f.caption.numbering,..f.caption.counter.at(f.location()))（续） #f.caption.body],font:hei))
          }
        })
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context if here().page()==first-page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Table #numbering(f.caption.numbering,..f.caption.counter.at(f.location())) #it.body],font:serif,fs:7.5pt,weight:"bold",lead:4.5pt)
          }
          parts.last()
        })}else{table.cell(colspan:hd.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(trans,cont,table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    context if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  show footnote.entry:set text(size:7.5pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.5pt)
  slots.body
  if not blind and s("acknowledgements")!=[]{block(sticky:true,above:16pt,below:8pt,ink[致谢]);s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    block(sticky:true,above:17pt,below:8pt,text("References",font:serif,size:10.5pt,weight:"bold"))
    render-bib(slots.bibliography,size:7.5pt,leading:7.5pt,entry-spacing:7.5pt,hanging-indent:21pt)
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
  if s("appendix")not in (none,[],[ ]){render-appendix(s("appendix"), bare:{block(sticky:true,above:16pt,below:8pt,ink[附录])})}
  if not first-foot and fh>0pt{fund()}
}
