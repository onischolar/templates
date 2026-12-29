#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let b=meta.is_blind
  let anon(k)=if b{""}else{g(k)}
  let dr=g("doctorate")==true
  let pr=g("professional")==true
  let press=not b and g("press")==true
  let dn=if dr{"博士"}else{"硕士"}
  let typ=if pr{"专业学位"}else{"学术学位"}
  let tyen=if pr{"Professional degree"}else{"Academic degree"}
  let major=if pr{[专业类别]}else{[学科名称]}
  let de=if g("degree_en")!=""{g("degree_en")}else if dr{if pr{"Doctor of Engineering"}else{"Doctor of Philosophy"}}else if pr{"Master of Engineering"}else{"Master of Science"}
  let school="西安建筑科技大学"
  let en="Xi’an University of Architecture and Technology"
  let names=if b{()}else{meta.authors.map(x=>x.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let margin=(inside:30mm,outside:25mm,top:30mm,bottom:20mm)
  let sheet=(paper:"a4",margin:margin)
  let leaf(x)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);x})
  let cen(x,n:16pt,f:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let blockline(x)=block({set par(first-line-indent:0pt);x})
  let cells(x)=x.split("｜")
  let records(s)=s.split("\n").filter(x=>x!="").map(cells)
  let hands(rows)=table(columns:(28mm,38mm,31mm,1fr),align:center+horizon,inset:6pt,
    ..rows.map(((a,x))=>(a,..x.map(y=>[#y]))).flatten())
  let attach(path)=oni-embed-pdf-pages(path,pages:(1,))
  let verso()=if press{leaf([])}
  let pack(x,y)=grid(columns:(31mm,1fr),row-gutter:8pt,column-gutter:5pt,align:right+horizon,
    ..x.zip(y).map(((k,v))=>(text(k,font:black,weight:"bold",size:14pt),
      block(width:95%,stroke:(bottom:.5pt),inset:(bottom:3pt),cen(v,n:14pt,f:black,w:"regular")))).flatten())
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  if b and dr and g("innovation_pdf")!=""{attach(g("innovation_pdf"))}
  if not b{
    let cover(outer)={
      set par(first-line-indent:0pt)
      if outer{align(right,[分类号：#g("class_code")])}else{v(6mm)}
      v(8mm);align(center,image("school-name.png",width:71mm))
      v(8mm);cen([#(dn)学位论文],n:if outer{38pt}else{36pt},f:face)
      v(3mm);cen([（#typ）],n:16pt,f:face)
      v(13mm);cen(underline(meta.title),n:16pt)
      v(1fr)
      align(center,block(width:86%,pack(([作者姓名：],[学　　号：],[所在学院：],[#major：],[指导教师：],[答辩日期：]),
        (names.join("、"),g("student_number"),g("school"),g("major"),g("supervisor"),g("defense_date")))))
      v(20mm)
    }
    let spine=g("spine_mm",d:0)
    let strip(vv,extent)=context{
      let t=text(vv,font:black,size:10.5pt)
      let width=measure(t).width
      align(center+horizon,rotate(90deg,reflow:true,scale(x:if width>extent{extent/width*100%}else{100%},reflow:true,t)))
    }
    if g("outer_cover_pdf")!=""{attach(g("outer_cover_pdf"))}
    else if press and spine >= 5{
      let sw=calc.min(spine,80)*1mm
      page(width:420mm+sw,height:297mm,margin:0mm,header:none,footer:none,numbering:none,
        grid(columns:(210mm,sw,210mm),rows:297mm,[],block(width:100%,height:100%,inset:(y:15mm),[
          #grid(rows:(112mm,70mm,85mm),columns:100%,strip([论文题目 #meta.title],108mm),
            strip([学号 #g("student_number")　作者姓名 #names.join("、")],68mm),strip([指导教师 #g("supervisor")],81mm))
        ]),block(height:100%,inset:(top:30mm,bottom:20mm,left:30mm,right:25mm),cover(true))))
    }else{leaf(cover(true))}
    verso();leaf(cover(false));verso()
    leaf({
      cen((if g("title_en") not in (none,""){g("title_en")}else{meta.title}),n:22pt,f:latin-serif);v(1fr)
      cen([A dissertation submitted to\ #en\ in partial fulfillment of the requirements\ for the degree of\ #de],n:14pt,f:latin-serif,w:"regular")
      v(1fr)
      cen([By\ #g("author_en")\ Supervisor: #g("supervisor_en")\ #g("major_en")\ #g("defense_date_en")],n:14pt,f:latin-serif,w:"regular")
    });verso()
    if g("adviser_team")!=""{
      leaf({cen([指导教师团队],n:22pt);v(20mm);cen(meta.title,n:18pt);v(18mm)
        hands((([指导教师团队],("姓名","职称","工作单位")),..records(g("adviser_team")).enumerate().map(((i,x))=>(if i==0{[负责人]}else{[成员]},(x+("","","")).slice(0,3)))))})
      verso()
    }
    leaf({
      cen([#(dn)学位论文答辩委员会],n:22pt);v(20mm);cen(meta.title,n:18pt);v(25mm)
      let rows=records(g("committee"));if rows.len()==0{rows=((),(),(),(),(),(),())}
      hands((([答辩人姓名],(names.join("、"),"","")),([答辩时间],(g("defense_date"),"","")),([答辩委员会],("姓 名","职 称","工作单位")),
        ..rows.enumerate().map(((i,x))=>(if i==0{[主　席]}else{[委　员]},(x+("","","")).slice(0,3)))))
    });verso()
    if g("statement_pdf")!=""{attach(g("statement_pdf"))}
    else{leaf({
      cen([学位论文独创性声明]);v(8pt)
      [本人郑重声明：所呈交的学位论文系在指导教师或指导教师团队指导下本人独立完成的研究成果。尽我所知，除论文中明确注明引用的内容外，论文内容不包含其他个人或集体完成或已发表的研究成果，也不包含本人或其他人已用于其他学位申请的论文和成果。对论文的研究工作做出重要贡献的个人和集体，均已在论文中作了明确的说明并已致谢。]
      parbreak();[申请学位论文及其相关资料若有不实之处，本人承担一切相关责任。]
      v(12pt);[论文作者签名：　　　　　　　　　日期：　　 年　 月　 日]
      v(16mm);cen([学位论文知识产权声明]);v(8pt)
      [我们所提交的学位论文及相关的职务作品是在西安建筑科技大学攻读学位期间完成的成果，知识产权归属西安建筑科技大学。论文作者离校后，或学位论文指导教师离职后，发表、使用学位论文或与该论文直接相关的学术论文或成果时，署名单位仍然为西安建筑科技大学。]
      parbreak();[我们完全了解学校有关保存、使用学位论文的规定，即：学校有权保留并向国家有关部门或机构送交学位论文的复印件和电子文档，可以采用影印、缩印或者其他复制手段保存和汇编学位论文，允许本论文被查阅和借阅，学校可以公布论文的全部或部分内容，可在 #(if g("release")=="1"{"☑"}else{"□"})一年/#(if g("release")=="2"{"☑"}else{"□"})两年/#(if g("release")=="3"{"☑"}else{"□"})三年（此处未勾选的，默认为即时公开）以后授权中国学术期刊（光盘版）电子杂志社、中国科学技术信息研究所等单位将本学位论文全部内容收录到有关“学位论文数据库”之中，在网络上全文发布并通过网络向社会公众提供信息服务。保密论文在保密期内遵守有关保密规定，解密后适用于此声明。]
      v(10pt);[论文作者签名：　　　　　　　　　日期：　　 年　 月　 日]
      v(8pt);[指导教师签名：　　　　　　　　　日期：　　 年　 月　 日]
    })}
    verso()
  }
  let bodynum(l)=query(<xauat-body>).any(z=>z.location().page()<=l.page())
  let logical(l)={
    let pg=l.page()
    let root=query(if bodynum(l){<xauat-body>}else{<xauat-front>}).at(0,default:none)
    let root=if root==none{pg}else{root.location().page()}
    let num=1;let prev=root
    if not press{
      for q in query(heading.where(level:1)).map(x=>x.location().page()).fold((),(a,v)=>if v in a{a}else{a+(v,)}).filter(x=>root < x and x <= pg){
        num+=q - prev
        if calc.even(num){num+=1}
        prev=q
      }
    }
    num + pg - prev
  }
  let folio(l)=if bodynum(l){str(logical(l))}else{numbering("I",logical(l))}
  let hd(loc)=query(heading.where(level:1)).filter(z=>z.location().page()<=loc.page()).at(-1,default:none)
  let hpre(e)=if e.numbering==none{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#(if e.level==1{h(1em)}else{h(.26em)})]}
  let chapter(loc)={
    let entry=query(heading.where(level:1)).filter(z=>z.numbering!=none and z.location().page()<=loc.page()).at(-1,default:none)
    if entry==none{1}else{counter(heading).at(entry.location()).first()}
  }
  let filler(l)=press and {
    let q=query(<xauat-odd-break>);let n=l.page()
    q.slice(0,calc.max(0,q.len() - 1)).enumerate().any(((i,x))=>x.value=="before" and x.location().page() < n and n < q.at(i+1).location().page())
  }
  let current()=context{
    let l=here();let n=logical(l)
    let k=hd(l)
    if k!=none and not filler(l){
      if calc.odd(n){cen([#hpre(k)#k.body],n:10.5pt,f:face,w:"regular")}
      else{cen([#(if b{""}else{school})#(dn)学位论文],n:10.5pt,f:face,w:"regular")}
      v(3pt);line(length:100%,stroke:1pt);v(-3pt);line(length:100%,stroke:.5pt)
    }
  }
  let footing()=context{
    let n=logical(here())
    if not filler(here()){align(if calc.odd(n){right}else{left},text(folio(here()),font:latin-serif,size:10.5pt))}
  }
  let num(..x)=if x.pos().len()==1{[第#x.pos().first()章]}else{x.pos().map(str).join(".")}
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level;let n=(16pt,14pt,12pt,12pt).at(l - 1,default:12pt)
    let t=context text([#hpre(it)#it.body],font:if l<=2{black}else{face},size:n,weight:"bold")
    let gap=if l==1{16pt}else if l<=3{n/2}else{6pt}
    block(width:100%,above:gap,below:gap,sticky:true,{
      if l<=3{set par(leading:0pt,spacing:0pt,first-line-indent:0pt);if l==1{align(center,t)}else{align(left,t)}}
      else{align(left,t)}
    })
  }
  let title(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let toc=context{
    for e in query(heading).filter(x=>x.outlined and x.level<=3){
      block(above:10pt,link(e.location(),pad(left:(e.level - 1)*12pt,
        text([#hpre(e)#e.body #box(width:1fr,repeat[.]) #folio(e.location())],font:if e.level==1{black}else{face},size:12pt))))
    }
  }
  let new(odd:false)={
    if press and odd{
      [#metadata("before")<xauat-odd-break>]
      pagebreak(weak:true,to:"odd")
      [#metadata("after")<xauat-odd-break>]
    }else{pagebreak(weak:true)}
  }
  let kws(l,x,sep)=if x.len()>0{v(14pt);blockline([#text(l,font:black,weight:"bold")#x.join(sep)])}
  let cap(t)=if t==""{t}else{upper(t.first())+t.slice(t.first().len())}
  set page(..sheet,header:current(),header-ascent:2.5mm,footer:footing(),footer-descent:2.5mm,numbering:none)
  [#metadata(none)<xauat-front>]
  if "abstract" in slots{
    
    cen(meta.title,n:18pt);align(center,[学位类型：#typ\ 学科专业：#g("major")])
    title([摘　要]);slots.abstract;kws([关键词：],meta.keywords_list,"；")
    if g("thesis_type")!=""{v(14pt);blockline([#text([论文类型：],font:black,weight:"bold")#g("thesis_type")])}
    if anon("funding")!=""{footnote(anon("funding"),numbering:n=>text("*"))}
    new(odd:true)
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en");cen((if g("title_en") not in (none,""){g("title_en")}else{meta.title}),n:18pt,f:latin-serif)
    align(center,[Type of Degree: #tyen\ Specialty: #g("major_en")])
    title([ABSTRACT]);slots.at("abstract-en");kws([Keywords: ],meta.keywords_en_list.map(cap),"; ")
    if g("thesis_type_en")!=""{v(14pt);blockline([#text([Type of Thesis: ],weight:"bold")#g("thesis_type_en")])}
    if anon("funding_en")!=""{footnote(anon("funding_en"),numbering:n=>text("*"))}
    new(odd:true)
  }
  let kids(x)=if x.func()==[].func(){x.children}else{(x,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{title([目　录],listed:false);toc;new(odd:true)}
  if "symbols" in slots{title([主要符号表]);slots.symbols;new(odd:true)}
  [#metadata(none)<xauat-body>];counter(heading).update(0)
  show heading.where(level:1):it=>{if it.numbering!=none{new(odd:true)};it}
  let number(sel,n)=context{
    let all=query(sel)
    let target=all.at(n - 1,default:none)
    if target==none{[1.#n]}else{
      let bucket(loc)={
        let start=query(<xauat-app>).at(0,default:none)
        if start==none or start.location().page()>loc.page(){chapter(loc)}
        else{
          let idx=query(heading.where(level:1)).filter(x=>x.numbering!=none and start.location().page()<=x.location().page() and x.location().page()<=loc.page()).len()
          numbering("A",calc.max(1,idx))
        }
      }
      let c=bucket(target.location())
      let i=all.slice(0,calc.min(n,all.len())).filter(x=>bucket(x.location())==c).len()
      [#(c).#i]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(1em))
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{
          block(inset:(bottom:5pt),cen([表 #number(ts,counter(ts).at(f.location()).first()) #f.caption.body（续）],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:t.columns,table.header(r,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:1pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  let translated(f,txt,s)=context{
    if txt!=[]{
      cen([#s #number(if s=="Figure"{fs}else{ts},counter(if s=="Figure"{fs}else{ts}).at(f.location()).first())#h(1em)#txt],
        n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:face,size:10.5pt)
    set par(first-line-indent:0pt,leading:3.5pt,justify:false)
    let x=if k.body.func()==align{k.body.body}else{k.body}
    context layout(size=>align(if measure(x).width>size.width{left}else{center},x))
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{show block.where(above:.35em):k=>block(above:4pt,k.body);x}
    f
  }
  show figure.where(kind:table):f=>{
    set text(size:10.5pt)
    if f.caption==none or f.body.func()!=[].func(){chart(f)}
    else{
      let extra=f.body.children.last()
      show figure.caption.where(position:top):k=>[
        #k
        #{show block.where(above:.35em):x=>if x.body.func()!=align{translated(f,x.body,"Table")};extra}
      ]
      show block.where(above:.35em):x=>if x.body.func()==align{annotate(x)}
      chart(f)
    }
  }
  set math.equation(numbering:n=>[(#number(eq,n))],number-align:right)
  set footnote(numbering:n=>if n<=20{str.from-unicode(9311+n)}else{[(#n)]})
  show footnote.entry:set text(font:face,size:9pt)
  slots.body
  if slots.bibliography!=none{
    new(odd:true);title([参考文献]);render-bib(slots.bibliography,size:12pt,leading:3pt)
  }
  if not b and "acknowledgements" in slots{new(odd:true);title([致谢]);slots.acknowledgements}
  if "appendix" in slots{
    new(odd:true);[#metadata(none)<xauat-app>]
    counter(heading).update(0)
    set heading(numbering:(..x)=>if x.pos().len()==1{[附录 #numbering("A",x.pos().first())]}else{numbering("A.1",..x.pos())})
    let xs=kids(slots.appendix)
    let first=xs.position(z=>z.func()==heading and z.fields().at("depth",default:z.fields().at("level",default:1))==1)
    if first==none{title([附录]);slots.appendix}
    else{
      let intro=xs.slice(0,first)

      xs.at(first);intro.join();xs.slice(first+1).join()
    }
  }
  if not b and "publications" in slots{
    new(odd:true);title([攻读#(dn)学位期间取得的研究成果]);{set enum(numbering:"[1]");slots.publications}
  }
  if b and g("publications_blind")!=""{
    new(odd:true);title([攻读#(dn)学位期间取得的研究成果])
    for (i,x) in g("publications_blind").split("\n").filter(x=>x!="").enumerate(){blockline([\[#(i+1)\] #x])}
  }
}
