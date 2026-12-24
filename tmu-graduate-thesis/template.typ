#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let dr=g("doctorate")==true
  let pr=g("professional")==true
  let press=g("press")==true and not blind
  let public=g("private")!=true
  let dn=if dr{"博士"}else{"硕士"}
  let dnspace=if dr{"博 士"}else{"硕 士"}
  let zz=if pr{"专 业 学 位"}else{"学 术 学 位"}
  let zzbl=if pr{"专业学位"}else{"学术学位"}
  let de=if dr{"DOCTORAL DISSERTATION"}else{"MASTER’S DISSERTATION"}
  let n1=if pr{"专业学位名称"}else{"一级学科"}
  let n2=if pr{"专业学位领域"}else{"二级学科/方向"}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let setleaf=(paper:"a4",margin:(x:32mm,y:25mm))
  let sheet=(paper:"a4",margin:(x:32mm,y:38mm))
  let leaf(x)=page(..setleaf,header:none,footer:none,numbering:none,{set par(spacing:0pt);x})
  let t(x,n:14pt,f:black,w:"bold")=text(x,font:f,size:n,weight:w)
  let blockline(x)=block({set par(first-line-indent:0pt);x})
  let centertext(x,n:14pt,f:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    t(x,n:n,f:f,w:w)
  }))
  let lefttext(x,n:14pt,f:black,w:"bold")=block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:4pt);t(x,n:n,f:f,w:w)})
  let twocol(a,b)=grid(columns:(1fr,1fr),align:(left,right),a,b)
  let field(x,k)=grid(columns:(auto,1fr),column-gutter:3pt,row-gutter:8pt,
    ..x.zip(k).map(((a,b))=>(t([#a：],n:15pt),t(b,n:15pt))).flatten())
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  let yr=g("year",d:"二〇二六")
  let dt=[#yr 年 #g("month")]
  let supvars=([分 类 号：#g("class_code")],[学校代码：1 0 0 6 2],[#(if public{"公开"}else{"不公开"})],[学　号：#g("student_number")])
  let filled=field((n1,n2,"论文作者","导　　师"),(g("major"),g("field"),names.join("、"),g("supervisor")))
  let cv=leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    set text(font:black,size:10.5pt,weight:"bold")
    grid(columns:(1fr,1fr),row-gutter:10pt,align:(left,right),..supvars)
    v(15mm);align(center,image("school-name.png",width:106mm))
    v(12mm);lefttext([#dnspace 学 位 论 文（#zz）],n:22pt)
    v(4mm);lefttext(de,n:14pt,f:latin-serif)
    v(13mm);lefttext([论文题目：#meta.title],n:18pt,f:face)
    v(4mm);lefttext([T I T L E　#g("title_en")],n:14pt,f:latin-serif)
    v(1fr);align(center,block(width:74%,filled));v(8mm)
    centertext([天 津 医 科 大 学 研 究 生 院],n:15pt)
    v(3pt);centertext(dt,n:15pt)
  })
  if blind{
    leaf({
      v(37mm);centertext([#dnspace 学 位 论 文],n:42pt)
      v(24mm);lefttext([论文题目：#meta.title],n:15pt)
      v(1fr)
      align(center,block(width:70%,field(("学位类别","学生类别","专业名称","研究方向"),
        (zzbl,if g("equivalent")==true{"同等学力"}else{"全日制"},g("major"),g("review_field")))))
      v(24mm);centertext([#yr 年],n:15pt);v(8mm)
    })
  }else{
    if press{
      let f=if dr{"doctoral-press.jpg"}else{"master-press.jpg"}
      let cover=page(width:if dr{438mm}else{433mm},height:301mm,margin:0mm,header:none,footer:none,
        numbering:none,background:image(f,width:100%,height:100%,fit:"stretch"),{
        place(dx:224mm,dy:8mm,block(width:185mm,{set text(font:black,size:12pt,weight:"bold");grid(columns:(1fr,1fr),row-gutter:2pt,align:(left,right),..supvars)}))
        place(dx:355mm,dy:71mm,t([（#zzbl）],n:16pt))
        place(dx:299mm,dy:110mm,block(width:112mm,{lefttext(meta.title,n:18pt,f:face);v(3pt);lefttext(g("title_en"),n:14pt,f:latin-serif)}))
        place(dx:287mm,dy:200mm,block(width:120mm,filled))
        place(dx:283mm,dy:264mm,block(width:125mm,centertext([天津医科大学研究生院\ #dt],n:15pt)))
        place(dx:207mm,dy:42mm,block(height:232mm,width:12mm,{
          let vert(x,m)={
            let a=x.clusters();let n=calc.min(12pt,m/calc.max(1,a.len()))
            align(center,{for c in a{block(width:100%,align(center,t(c,n:n,f:face)))}})
          }
          grid(columns:100%,rows:(158mm,74mm),vert(str(meta.title),152mm),vert(names.join("、"),70mm))
        }))
      })
      cover
    }else{cv}
    cv
    if g("signed_pdf")!=""{oni-embed-pdf-pages(g("signed_pdf"),pages:range(1,calc.max(1,calc.floor(g("signed_pages",d:1)))+1))}
    else{leaf({
      v(4mm);centertext([学位论文原创性声明],n:18pt);v(15pt)
      [本人郑重声明：所呈交的论文是我个人在导师指导下独立进行研究工作取得的研究成果。除了文中特别加以标注引用的内容和致谢的地方外，论文中不包含任何其他个人或集体已经发表或撰写过的研究成果，与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(22pt);align(right,[学位论文作者签名：　　　　　　　　日期：　　 年　 月　 日])
      v(26mm);centertext([学位论文版权使用授权书],n:18pt);v(15pt)
      [本学位论文作者完全了解天津医科大学有关保留、使用学位论文的规定，即：学校有权将学位论文的全部或部分内容编入有关数据库进行检索，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅和借阅。同意学校向国家有关部门或机构送交论文，并编入有关数据库。]
      v(14pt);blockline([本论文属于：#(if public{[□ 不公开　　☑ 公开]}else{[☑ 不公开　　□ 公开]})])
      v(16pt);align(right,[学位论文作者签名：　　　　　　　　日期：　　 年　 月　 日])
      v(9pt);align(right,[导 师 签 名：　　　　　　　　日期：　　 年　 月　 日])
    })}
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let plain(c)=if c.func()==text{c.text}else if c.func()==[].func(){c.children.map(plain).join("")}else{""}
  let nameset=("前言":"intro","全文结论":"conclusion","结论":"conclusion","综述":"lit","综述参考文献":"litref","个人简历":"bio")
  let groups=(main:[],intro:[],conclusion:[],lit:[],litref:[],bio:[])
  let part="main"
  for c in kids(slots.body){
    let fields=c.fields()
    let raw=if c.func()==heading and fields.at("depth",default:fields.at("level",default:1))==1{plain(fields.at("body"))}else{""}
    let next=nameset.at(raw,default:none)
    if next!=none{part=next}else{if part=="intro" and raw!=""{part="main"};groups.at(part)+=c}
  }
  let chsingle=g("single")==true
  let fmt(..nums)={
    let xs=nums.pos()
    if xs.len()==1{if not chsingle{[#numbering("一",xs.first())、]}}
    else if chsingle{xs.slice(1).map(str).join(".")}else{xs.map(str).join(".")}
  }
  let new()=pagebreak(weak:true)
  let full="abstract" in slots or "abstract-en" in slots or groups.intro!=[] or slots.bibliography!=none
  let pg(l)={
    let n=counter(page).at(l).first()
    if query(<tmu-body>).any(x=>x.location().page()<=l.page()){str(n)}else{numbering("I",n)}
  }
  set page(..sheet,
    header:if blind{none}else{align(center,block(width:100%,{set par(first-line-indent:0pt);t([天津医科大学#(dn)学位论文],f:face,n:10.5pt,w:"regular");v(2pt);line(length:100%,stroke:.45pt)}))},
    header-ascent:6mm,footer:context centertext(pg(here()),n:10.5pt,f:latin-serif,w:"regular"),footer-descent:5.6mm,numbering:none)
  counter(page).update(1)
  set heading(numbering:fmt)
  show heading:it=>{
    let n=if it.level<=2{14pt}else if it.level==3{12pt}else{11pt}
    let x=context{
      let pre=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#(if it.level==1{h(.15em)}else{h(.4em)})]}
      t([#pre#it.body],n:n)
    }
    block(width:100%,above:if it.level==1{8pt}else{5pt},below:if it.level==1{10pt}else{5pt},sticky:true,if it.level==1{align(center,x)}else{align(left,x)})
  }
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  let toc=context{
    for x in query(heading).filter(z=>z.outlined and z.level<=3){
      let pre=if x.numbering==none{[]}else{[#numbering(x.numbering,..counter(heading).at(x.location()))#h(.5em)]}
      block(above:4pt,link(x.location(),pad(left:(x.level - 1)*12pt,
        text([#pre#x.body #box(width:1fr,repeat[…]) #pg(x.location())],font:face,size:12pt))))
    }
  }
  let key(l,items)=if items.len()>0{v(1fr);blockline([#t(l)#items.join(" ")])}
  if "abstract" in slots{title([中文摘要]);slots.abstract;key([关键词：],meta.keywords_list);new()}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    title([Abstract]);slots.at("abstract-en");key([Keywords: ],meta.keywords_en_list);new()
  }
  if full{title([目录],listed:false);toc;new()}
  if "symbols" in slots{title([缩略语/符号说明]);slots.symbols;new()}
  counter(page).update(1);[#metadata(none)<tmu-body>];counter(heading).update(0)
  if groups.intro!=[]{
    title([前言]);{set heading(numbering:none);groups.intro};new()
  }
  counter(heading).update(0)
  show heading.where(level:1):it=>{if it.numbering!=none{new()};it}
  let chapter(l)={
    let all=query(heading.where(level:1)).filter(x=>x.numbering!=none and x.location().page()<=l.page())
    if all.len()==0{1}else{counter(heading).at(all.last().location()).first()}
  }
  let number(sel,n)=context{
    let all=query(sel);let ref=all.at(n - 1,default:none)
    if ref==none{n}else{
      let this(l)={
        let p=query(<tmu-appendix>).at(0,default:none)
        if p!=none and p.location().page()<=l.page(){"A"}else{chapter(l)}
      }
      let c=this(ref.location())
      if chsingle{n}else{[#c.#(all.slice(0,calc.min(n,all.len())).filter(x=>this(x.location())==c).len())]}
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(1em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<kmust-caption-en>]
      centertext([#lang #number(if lang=="Figure"{fs}else{ts},counter(if lang=="Figure"{fs}else{ts}).at(f.location()).first())#h(2em)#txt],
        n:12pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:face,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:0pt,justify:true)
    if k.body.func()==align{k.body.body}else{k.body}
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{
      show block.where(above:.35em):k=>block(above:4pt,k.body)
      align(center,x)
    }
    if f.placement==none{block(above:15.6pt,below:15.6pt,f)}else{f}
  }
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{
          block(inset:(bottom:5pt),centertext([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:t.columns,table.header(r,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:.6pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  show figure.where(kind:table):f=>{
    if f.caption==none or f.body.func()!=[].func(){chart(f)}
    else{
      let extra=f.body.children.last()
      show figure.caption.where(position:top):k=>[
        #k
        #{
          show block.where(above:.35em):x=>if x.body.func()!=align{translated(f,x.body,"Table")}
          extra
        }
      ]
      show block.where(above:.35em):x=>if x.body.func()==align{annotate(x)}
      chart(f)
    }
  }
  set math.equation(numbering:n=>[(#number(eq,n))],number-align:right)
  show footnote.entry:set text(font:face,size:10.5pt)
  groups.main
  if groups.conclusion!=[]{new();title(if dr{[全文结论]}else{[结论]});groups.conclusion}
  if slots.bibliography!=none{new();title([参考文献]);render-bib(slots.bibliography,size:12pt,leading:3.6pt)}
  if "appendix" in slots{
    new();[#metadata(none)<tmu-appendix>];title([附录])
    {show heading.where(depth:1):set heading(level:2,numbering:none)
     set heading(numbering:none);slots.appendix}
  }
  if groups.lit!=[]{
    new();title([综述])
    if g("review_title")!=""{centertext(g("review_title"))}
    {set heading(numbering:none);groups.lit}
  }
  if groups.litref!=[]{
    title([综述参考文献])
    set par(first-line-indent:0pt)
    {set enum(numbering:"[1]");groups.litref}
  }
  if not blind and "acknowledgements" in slots{new();title([致谢]);slots.acknowledgements}
  if not blind and ("biography" in slots or "publications" in slots or groups.bio!=[]){
    new();title([个人简历])
    blockline(twocol([姓名：#names.join("、")],[性别：#g("gender")]))
    blockline(twocol([出生年月：#g("birth")],[籍贯：#g("home_place")]))
    if "biography" in slots{v(6pt);blockline(t([主要学习和工作经历：],n:12pt));slots.biography}
    if groups.bio!=[]{groups.bio}
    if "publications" in slots{v(6pt);blockline(t([在学期间学术成果情况：],n:12pt));set enum(numbering:"[1]");slots.publications}
  }
}
