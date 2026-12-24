
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))=context{
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let b=meta.is_blind
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let names-en=authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")
  let dr=g("doctoral")==true
  let pro=g("professional")==true
  let d=if dr{"博士"}else{"硕士"}
  let field=g("degree_field")
  let degree-cn=if field.ends-with(d){field}else{field+d}
  let latin=latin-serif
  let cn=latin+zh-serif
  let hei=latin-sans+zh-sans
  let fang=latin+zh-fangsong
  let bm=(paper:"a4",margin:30mm)
  let text-at(x,n:12pt,f:cn,w:"regular")=text(x,font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
  let centered(x,n:12pt,f:cn,w:"regular",gap:4pt)=align(center,{
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    text-at(x,n:n,f:f,w:w)
  })
  let bare(x,m:30mm)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,x)
  let br()=pagebreak(weak:true)
  let title=meta.title
  let en=g("title_en")
  let cover-en=if g("degree_title_en")!=""{g("degree_title_en")}else if pro{""}else if dr{"Doctor of Philosophy"}else if g("arts_master")==true{"Master of Arts"}else{"Master of Science"}
  set document(title:title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true))
  if b and g("blind_cover_pdf")!=""{oni-embed-pdf-pages(g("blind_cover_pdf"))}
  else{
    bare(m:(left:40mm,right:40mm,top:60mm,bottom:60mm),{
      if g("secret_level")!=""{align(right,text-at([#g("secret_level")★#g("secret_year")年],n:16pt));v(12pt)}
      centered(title,n:26pt,f:hei,w:"bold",gap:6.5pt);v(16pt)
      centered([（申请清华大学#degree-cn#if pro{[专业]}学位论文）],n:16pt)
      v(1fr)
      let fields=((if pro{"专业领域"}else{"学科"},g("discipline")),)
      let person=if b{
        if g("blind_hide_supervisor_explicit")==true{fields+(("指导教师","导师隐名"),)}else{fields}
      }else{
        (("培养单位",g("school")),)+fields+(("研究生",names.join("、")),("指导教师",g("supervisor")),(if g("joint_role")==""{"联合指导教师"}else{g("joint_role")},g("joint_supervisor")))
      }
      let nz=person.filter(x=>x.last()!="")
      if nz.len()>0{
        align(center,grid(columns:(112pt,1fr),align:(right+top,left+top),column-gutter:14pt,row-gutter:11pt,
          ..nz.map(((k,v))=>({set par(first-line-indent:0pt,justify:false);text-at([#k：],n:16pt,f:fang)},{set par(first-line-indent:0pt,justify:false);text-at(v,n:16pt,f:fang)})).flatten()))
      }
      v(1fr)
      if not b and g("deposit_date")!=""{centered(g("deposit_date"),n:16pt)}
    })
    if en!=""{
      bare(m:(left:36mm,right:36mm,top:55mm,bottom:50mm),{
        centered(en,n:20pt,f:latin-sans,w:"bold");v(15pt)
        if cover-en!=""{
          centered([Submitted to Tsinghua University in partial fulfillment of the requirements for the degree of],f:latin)
          v(8pt);centered([#if pro{[professional degree of ]}#cover-en],n:16pt,f:latin)
        }
        v(1fr)
        if not b{
          if names-en.len()>0{centered([By #names-en.join(", ")],n:15pt,f:latin);v(9pt)}
          if g("supervisor_en")!=""{centered([Supervisor: #g("supervisor_en")],f:latin);v(7pt)}
          if g("joint_supervisor_en")!=""{centered([Joint Supervisor: #g("joint_supervisor_en")],f:latin)}
          v(1fr)
          if g("deposit_date_en")!=""{centered(g("deposit_date_en"),n:14pt,f:latin)}
        }else if g("blind_hide_supervisor_explicit")==true{centered([导师隐名],f:cn)}
      })
    }
  }
  let rows(k,n)=g(k).split("\n").filter(x=>x!="").map(x=>{let y=x.split("｜");range(n).map(i=>y.at(i,default:""))})
  let record(x,n,desc)={
    v(24pt);centered(desc,n:14pt,f:hei,w:"bold");v(6pt)
    if x.len()==0{centered([无（全隐名评阅）])}
    else{grid(columns:(1fr,)*n,align:center,row-gutter:8pt,column-gutter:9pt,..x.flatten())}
  }
  if not b and (g("team")!="" or g("reviewers")!="" or g("committee")!=""){
    bare({
      centered(if g("team")==""{[学位论文公开评阅人和答辩委员会名单]}else{[学位论文指导小组、公开评阅人和答辩委员会名单]},n:16pt,f:hei,w:"bold")
      if g("team")!=""{record(rows("team",3),3,[指导小组名单])}
      record(rows("reviewers",3),3,[公开评阅人名单])
      if g("committee")!=""{record(rows("committee",4),4,[答辩委员会名单])}
    })
  }
  if not b and g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"))}
  else if not b{
    bare({
      centered([关于学位论文使用授权的说明],n:16pt,f:hei,w:"bold");v(24pt)
      [本人完全了解清华大学有关保留、使用学位论文的规定，即：]
      parbreak()
      [清华大学拥有在著作权法规定范围内学位论文的使用权，其中包括：]
      parbreak()
      [（1）已获学位的研究生必须按学校规定提交学位论文，学校可以采用影印、缩印或其他复制手段保存研究生上交的学位论文；]
      parbreak()
      [（2）为教学和科研目的，学校可以将公开的学位论文作为资料在图书馆、资料室等场所供校内师生阅读，或在校园网上供校内师生浏览部分内容；]
      parbreak()
      [（3）根据《中华人民共和国学位法》及上级教育主管部门要求，报送相应的学位论文。]
      parbreak()
      [本人保证遵守上述规定。]
      v(24pt)
      grid(columns:(1fr,1fr),row-gutter:14pt,[作者签名：#box(width:7em,stroke:(bottom:.5pt))[ ]],[导师签名：#box(width:7em,stroke:(bottom:.5pt))[ ]],[日　　期：#box(width:7em,stroke:(bottom:.5pt))[ ]],[日　　期：#box(width:7em,stroke:(bottom:.5pt))[ ]])
    })
  }
  let prefix(x)=if x.numbering==none{[]}else{context{
    let where=x.location();let n=numbering(x.numbering,..counter(heading).at(where))
    let ap=query(<thu-appendix-start>).at(0,default:none)
    if ap!=none and where.page()>=ap.location().page() and x.level==1{[附录 #n]}else{n}
  }}
  let page-at(m)=query(m).first().location().page(); let title-print(x)=[#if x.numbering!=none{[#prefix(x)#h(1em)]}#x.body]
  let running(from,last:none)=context{
    let pn=here().page()
    if last==none or pn <= page-at(last){
      let h=query(heading.where(level:1)).filter(x=>x.location().page()>=page-at(from) and x.location().page()<=pn).at(-1,default:none)
      if h!=none{centered(title-print(h),n:10.5pt)}
    }
  }
  let folio(form,last:none)=context{
    if last==none or here().page() <= page-at(last){centered(counter(page).display(form),n:10.5pt,f:latin)}
  }
  let sec(c,entry:true,f:hei)={
    show heading:x=>block(width:100%,sticky:true,above:24pt,below:18pt,centered(x.body,n:16pt,f:f,w:"bold"))
    heading(c,numbering:none,outlined:entry)
  }
  let toc()=context{
    let main=page-at(<thu-main>)
    for x in query(heading).filter(h=>h.outlined and h.level<=3){
      let l=x.location();let n=counter(page).at(l).first();let word=if x.level==1{hei}else{cn}
      block(width:100%,below:8pt,link(l,[
        #h((x.level - 1)*12pt)#text-at(title-print(x),f:word)#h(.5em)#box(width:1fr,repeat[.])#h(.5em)
        #text-at(numbering(if l.page() < main{"I"}else{"1"},n),f:latin)
      ]))
    }
  }
  let fi=figure.where(kind:image); let ta=figure.where(kind:table); let front-last=<thu-front-last>
  set page(..bm,header:running(<thu-front>,last:front-last),header-ascent:8mm,footer:folio("I",last:front-last),footer-descent:8mm,numbering:none)
  counter(page).update(1);[#metadata(none)<thu-front>]
  let abstracts(x,k,l,en:false)={
    sec(x,f:if en{latin-sans}else{hei})
    if en{set text(font:latin,lang:"en");s(k)}else{s(k)}
    if l.len()>0{v(12pt);block({
      set par(first-line-indent:0pt)
      if en{[#strong[Keywords: ]#l.join("; ")]}else{[#strong[关键词：]#l.join("；")]}
    })}
    br()
  }
  if s("abstract")!=[]{abstracts([摘要],"abstract",meta.keywords_list)}
  if s("abstract-en")!=[]{abstracts([Abstract],"abstract-en",meta.keywords_en_list,en:true)}
  sec([目录],entry:false);toc()
  if g("list_of_figures")==true and query(fi).any(x=>x.caption!=none){br();sec([插图清单]);outline(title:none,target:fi)}
  if g("list_of_tables")==true and query(ta).any(x=>x.caption!=none){br();sec([附表清单]);outline(title:none,target:ta)}
  if s("symbols")!=[]{br();sec([符号和缩略语说明]);s("symbols")}
  [#metadata(none)<thu-front-last>]
  pagebreak(weak:true,to:"odd")
  set page(..bm,header:running(<thu-main>),header-ascent:8mm,footer:folio("1"),footer-descent:8mm,numbering:none)
  [#metadata(none)<thu-main>];counter(page).update(1);counter(heading).update(0)
  show heading:x=>context{
    let i=calc.min(x.level,4)-1
    let n=(16pt,14pt,13pt,12pt).at(i)
    let a=(24pt,24pt,12pt,12pt).at(i)
    let z=if i==0{18pt}else{6pt}
    set par(first-line-indent:0pt,justify:false,leading:20pt - n,spacing:20pt - n)
    block(width:100%,above:a,below:z,sticky:true,
      align(if i==0{center}else{left},text-at(title-print(x),n:n,f:hei,w:"bold")))
  }
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption.where(position:bottom):set block(above:6pt,below:12pt)
  show figure.caption.where(position:top):set block(above:12pt,below:6pt)
  let fnum(f)=context numbering(f.numbering,..f.caption.counter.at(f.location()))
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):x=>{
      let lead=x.body.at("children",default:(x.body,)).first().at("text",default:"")
      if f.caption==none or x.body.func()==align or lead.starts-with("("){x}else{
        centered([Fig #fnum(f)#h(1em)#x.body],n:11pt,f:latin);parbreak()
      }
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>{
    let ch=f.body.at("children",default:())
    let trans=f.caption!=none and ch.len()==2 and ch.first().func()==table
    show block.where(above:.35em):x=>if not trans or x.body.func()==align{x}
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){t}else{
        let colspan=hd.children.len()
        let en=table.cell(colspan:colspan,inset:(top:2pt,bottom:3pt),context if trans and here().page()==f.location().page(){
          show block.where(above:.35em):x=>if x.body.func()!=align{centered([Table #fnum(f)#h(1em)#x.body],n:11pt,f:latin)}
          ch.last()
        })
        let more=table.cell(colspan:colspan,inset:(top:2pt,bottom:3pt),context if f.caption!=none and here().page()>f.location().page(){
          centered([续表 #fnum(f)#h(1em)#f.caption.body],n:11pt)
        })
        table(columns:t.columns,table.header(en,more,table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:1pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }
    }
    f
  }
  set math.equation(number-align:right); show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let notes=counter(footnote); let mark(n,pn)={
    let a=query(footnote)
    if n>0 and n<=a.len(){
      numbering("①",a.slice(0,n).filter(f=>f.location().page()==pn).len())
    }else{numbering("①",n)}
  }
  set footnote(numbering:n=>context mark(n,here().page())); set footnote.entry(indent:0pt)
  show footnote.entry:x=>context{
    let l=x.note.location()
    block(width:100%,breakable:false,{
      set text(font:cn,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:13.5pt,leading:2pt,spacing:2pt)
      [#link(l,mark(notes.at(l).first(),l.page()))#h(.5em)#x.note.body]
    })
  }
  let chapters(src,ap:false)={
    if ap{counter(heading).update(0)}
    set heading(numbering:(..ns)=>{
      let q=ns.pos()
      if ap{numbering("A.1",..q)}
      else if q.len()==1{[第 #q.first() 章]}else{numbering("1.1",..q)}
    })
    let render(xs)=if xs.len()>0{context{
      let i=counter(heading).get().first()
      let num(n,formula:false)=if i==0{str(n)}else{numbering(if ap and formula{"A-1"}else if ap{"A.1"}else{"1.1"},i,n)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:n=>num(n))
      show figure.where(kind:table):set figure(supplement:[表],numbering:n=>num(n))
      set math.equation(supplement:[式],numbering:n=>[(#num(n,formula:true))])
      xs.join()
    }}
    let nodes=src.at("children",default:(src,)); let top(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
    if ap{let k=nodes.position(top);if k==none{nodes=(heading(level:1)[],)+nodes}else if k>0{let a=nodes.slice(0,k);let mark=a.enumerate().filter(((_,x))=>repr(x.func())=="context").map(x=>x.first()).last(default:none);let anchor=if mark!=none{(a.at(mark),)}else{()};let intro=if mark!=none{a.slice(0,mark)+a.slice(mark+1)}else{a};nodes=anchor+(nodes.at(k),)+intro+nodes.slice(k+1)}}
    let xs=()
    for x in nodes{
      if x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true){
        render(xs);xs=();br()
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        x
      }else{xs.push(x)}
    }
    render(xs)
  }
  chapters(slots.body)
  if slots.bib_entries.len()>0{
    br();sec([参考文献])
    set text(size:10.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    slots.at("bib_manual", default: none)
    for e in slots.bib_entries{
      block(width:100%,breakable:false,above:3pt,below:5.5pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:10.5pt,e.label,e.body)}
      })
    }
  }else if slots.at("bibliography",default:none) not in (none,[]){br();sec([参考文献]);set text(size:10.5pt,top-edge:1em,bottom-edge:0pt);set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false);slots.bibliography}
  if s("appendix")!=[]{
    br();[#metadata(none)<thu-appendix-start>]
    chapters(s("appendix"),ap:true)
  }
  let section(x,k)=if s(k)!=[]{br();sec(x);s(k)}
  if not b{
    section([致谢],"acknowledgements")
    if g("declaration_pdf")!=""{br();sec([声明]);image("/"+g("declaration_pdf"),page:1,width:100%)}
    else if s("declaration")!=[]{section([声明],"declaration")}
    else{
      br();sec([声明])
      [本人郑重声明：所呈交的学位论文，是本人在导师指导下，独立进行研究工作所取得的成果#if g("secret_level")==""{[，不包含涉及国家秘密的内容]}。尽我所知，除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人享有著作权的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。]
      v(24pt);align(right,[作者签名：#box(width:7em,stroke:(bottom:.5pt))[ ]　日期：#box(width:7em,stroke:(bottom:.5pt))[ ]])
    }
    section([个人简历],"biography")
    section([在学期间完成的相关学术成果],"publications")
    section([指导教师评语],"supervisor-comments")
    section([指导小组评语],"advisory-comments")
    section([答辩委员会决议书],"defense-decision")
    section([生成式人工智能使用声明],"ai-disclosure")
    if s("private-supplements")!=[]{br();s("private-supplements")}
  }else{
    section([在学期间完成的相关学术成果],"publications-blind")
    section([生成式人工智能使用声明],"ai-disclosure-blind")
  }
}
