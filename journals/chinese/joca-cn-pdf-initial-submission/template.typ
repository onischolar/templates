#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context{
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let present(k)=s(k)!=[]
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let face=zh-serif
  let serif=latin-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let kai=zh-kai
  let extra=(left:-35.5pt,right:-21.35pt)
  let mw=490pt
  let units(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let uni=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let middle(c,font:face,fs:9pt,weight:"regular",lead:7pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(c,font:font,size:fs,weight:weight,top-edge:1em,bottom-edge:0pt))
  })
  let men(en:false)={
    let nkey=if en{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(nkey,default:"")!="")
    if valid.len()>0{
      let fn=if en{serif}else{kai}
      middle(valid.map(a=>{
        let ns=units(a,"affiliation").dedup().map(x=>uni.position(u=>u==x)).filter(i=>i!=none).map(i=>str(i + 1))
        [#a.at(nkey)#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
      }).join(if en{", "}else{"，"}),font:fn,fs:12pt,weight:"bold")
      let lines=uni.enumerate().map(((i,u))=>{
        let e=if en{people.map(a=>{
          let k=units(a,"affiliation").position(v=>v==u)
          if k==none{""}else{units(a,"affiliation_en").at(k,default:"")}
        }).find(t=>t!="")}else{u}
        if e not in (none,""){[#(i + 1). #e]}
      }).filter(v=>v!=none)
      if lines.len()>0{middle([(#lines.join(if en{"; "}else{"；"}))],font:if en{serif}else{face},fs:7.5pt,lead:9pt)}
    }
  }
  let note(k,label)=if p(k)!=""{[#label#p(k)]}
  let cinfo=people.find(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")
  let header=context{
    let n=here().page()
    pad(..extra,{
      set text(font:face,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      if n==1{
        grid(columns:(1.15fr,.8fr,1fr),row-gutter:2pt,align:(left,center,right),
          [Journal of Computer Applications],[ISSN 1001-9081],[],[计算机应用],[CODEN JYIIDU],link("https://www.joca.cn",[http://www.joca.cn]))
      }else{
        grid(columns:(1fr,1fr,1fr),align:(left,center,right),if calc.even(n){str(n)}else{[]},[计算机应用],if calc.odd(n){str(n)}else{[]})
      }
      v(2pt);line(length:100%,stroke:.4pt)
    })
  }
  let head-notes()={
    let fields=(note("manuscript_no",[稿件编号：]),note("contact_name",[本稿件需要修改时请联系作者：]),note("contact_phone",[手机号：]),note("contact_email",[邮箱：])).filter(x=>x!=none)
    if p("manuscript_doi")!=""{fields.push([doi:#link("https://doi.org/"+p("manuscript_doi"),p("manuscript_doi"))])}
    if fields.len()>0{block(above:3pt,below:5pt,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      text(fields.join([　]),font:face,size:9pt)
    })}
  }
  let foot()={
    set text(font:kai,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    let dt=(note("received",[收稿日期：]),note("revised",[修回日期：]),note("accepted",[录用日期：])).filter(x=>x!=none)
    if dt.len()>0{block(dt.join([；　]))}
    if p("funding")!=""{block([#strong[基金项目：]#p("funding")])}
    if not blind and present("biography"){block([#strong[作者简介：]#s("biography")])}
  }
  let paragraph(c,en:false)=block(width:100%,breakable:true,{
    let lead=if en{10pt}else{12.5pt}
    set text(font:if en{serif}else{kai},size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
    c
  })
  let front()={
    head-notes()
    v(15pt);middle(meta.title,font:hei,fs:18pt,weight:"bold")
    if people.len()>0{
      v(7pt);men()
      if cinfo!=none{middle([(\*通信作者电子邮箱：#cinfo.email)],font:face,fs:7.5pt)}
    }
    v(7pt)
    if present("abstract"){paragraph([#strong[摘　要：]#s("abstract")])}
    if meta.keywords_list.len()>0{paragraph([#strong[关键词：]#meta.keywords_list.join("；")])}
    if g("clc")!="" or g("doc_code")!=""{
      paragraph([#if g("clc")!=""{[#strong[中图分类号：]#g("clc")]}#if g("doc_code")!=""{[　#strong[文献标志码：]#g("doc_code")]}])
    }
    if g("title_en")!=""{v(10pt);middle(g("title_en"),font:serif,fs:16pt,weight:"bold")}
    if people.any(a=>a.at("name_en",default:"")!=""){v(4pt);men(en:true)}
    v(6pt)
    if present("abstract-en"){paragraph([#strong[Abstract: ]#s("abstract-en")],en:true)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],en:true)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:people.map(a=>a.name))
  let note-size=measure(block(width:mw,foot())).height
  let use-foot=note-size>0pt and note-size < 100pt
  let foot-height=if use-foot{note-size+11pt}else{0pt}
  set page(paper:"a4",columns:2,margin:(left:95.1pt,right:66.7pt,top:68pt,bottom:39.65pt+foot-height),
    header:header,header-ascent:25pt,footer:context if here().page()==1 and use-foot{
      pad(..extra,{line(length:32mm,stroke:.4pt);v(3pt);foot()})
    },footer-descent:14pt)
  set columns(gutter:22.4pt)
  set text(font:face,size:9pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.5pt,spacing:12.5pt,justify:true)
  let items=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let first=items.find(x=>x.func()==heading and x.depth==1)
  let zero=if first!=none and repr(first.body).match(regex("引言|绪论|前言|[Ii]ntroduction"))!=none{1}else{0}
  set heading(numbering:(..a)=>{
    let n=a.pos()
    numbering("1.1",n.first() - zero,..n.slice(1))
  })
  show heading:it=>context{
    let d=it.level
    let f=if d < 3{hei}else{kai}
    let gap=(5.5pt,4pt,2.5pt,2.5pt).at(d - 1,default:2.5pt)
    let prefix=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}else{[]}
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    block(sticky:true,above:gap,below:gap,text([#prefix#it.body],size:if d==1{12pt}else{9pt},font:f,weight:"bold"))
  }
  show regex("[!-~]{43,}"): t=>t.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:hei,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:serif,size:9pt,weight:"bold")[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    let token=("joca-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bil=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bil or it.body.func()==align{it}
    show table:t=>{

      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cont=table.cell(colspan:hd.children.len(),inset:0pt,context {let anchor=query(metadata).find(x=>x.value==token);if f.caption!=none and anchor!=none and here().page()>anchor.location().page(){
          middle([表 #f.caption.counter.display(f.caption.numbering)（续） #f.caption.body],font:hei);v(6pt)
        }})
        let trans=if bil{table.cell(colspan:hd.children.len(),inset:0pt,context if query(metadata).any(x=>x.value==token and x.location().page()==here().page()){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context middle([Tab. #f.caption.counter.display(f.caption.numbering) #it.body],font:serif,weight:"bold",lead:4pt)
          }
          parts.last()
        })}else{table.cell(colspan:hd.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(trans,cont,table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  show footnote.entry:set text(size:7.5pt,font:face)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let terms=(Theorem:"定理",Definition:"定义",Lemma:"引理",Proof:"证明",Proposition:"命题",Corollary:"推论",Conclusion:"结论",Algorithm:"算法")
  show figure.where(kind:"theorem").or(figure.where(kind:"definition"),figure.where(kind:"lemma"),figure.where(kind:"proof"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"conclusion"),figure.where(kind:"algorithm")):it=>{
    show regex("^(Theorem|Definition|Lemma|Proof|Proposition|Corollary|Conclusion|Algorithm)"): t=>text(terms.at(t.text),font:if t.text in ("Proof","Proposition","Corollary","Conclusion"){kai}else{hei},weight:"bold")
    it
  }
  let full()=pad(..extra,front())
  context if measure(front(),width:mw).height < 575pt-foot-height{
    place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,full()))
  }else{set page(columns:1);full()}
  slots.body
  let tail(k,t)=if present(k){heading(t,numbering:none);s(k)}
  let data-tail(k,t)=if p(k)!=""{heading(t,numbering:none);p(k)}
  if not blind{tail("acknowledgements",[致谢])}
  if slots.bibliography not in (none,[]){
    heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:7.5pt,leading:9.5pt,entry-spacing:9.5pt)
  }
  if present("appendix") {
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
    }
  if not blind{
    if note-size>=100pt{foot()}
    data-tail("funding_en",[Funding])
    if p("biography_en")!=""{p("biography_en")}
    data-tail("author_contributions",[作者贡献])
    data-tail("research_background",[研究背景])
    data-tail("funding_projects",[基金项目介绍])
  }
  tail("symbols",[矩阵、矢量／向量等变量符号说明])
}
