#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context{
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let s(k)=slots.at(k,default:[])
  let people=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let dr=g("doctoral")==true
  let pro=g("professional")==true and not dr
  let d=if dr{"博士"}else{"硕士"}
  let school=[江苏科技大学]
  let degree=if g("degree")==""{d}else{g("degree")}
  let thesis=[#d 学位论文]
  let kind=if pro{[专业硕士学位论文]}else{thesis}
  let paper=(paper:"a4",margin:(inside:28mm,outside:25mm,top:30mm,bottom:25mm))
  let rp(c,n:12pt,font:face,w:"regular")=text(c,size:n,font:font,weight:w,top-edge:1em,bottom-edge:0pt)
  let cen(c,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    rp(c,n:n,font:font,w:w)
  })
  let bare(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let br()=pagebreak(weak:true)
  let values(xs)=grid(columns:(auto,1fr),row-gutter:10pt,column-gutter:6pt,align:left+bottom,
    ..xs.map(((x,y))=>(x,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),y))).flatten())
  let blank=[　　　　　]
  let title=meta.title
  let person=people.join("、")
  let dated=g("date")
  let make-cover()=bare({
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(right,block(width:155pt,values((([学校代码：],[10289]),([分类号：],g("clc")),([密　级：],g("classification")),([学　号：],p("student_id"))))))
    v(14mm);cen(school,n:28pt,font:hei,w:"bold");v(10pt);cen(kind,n:30pt,font:hei,w:"bold")
    if pro{v(7pt);cen([（全日制专业学位）],n:14pt)}
    v(1fr);cen(title,n:22pt,w:"bold");v(1fr)
    grid(columns:(1fr,1fr),column-gutter:16pt,align:left+top,
      values((([研究生姓名],person),([申请学位类别],degree),(if pro{[专业领域]}else{[学科专业]},g("major")),([研究方向],g("research")),([答辩委员会主席],p("chair")))),
      values((([导师姓名],p("advisor")),([学位授予单位],school),([论文提交日期],g("submitted")),([论文答辩日期],g("defense")),([评阅人],p("reviewers")))))
    v(20pt);cen(dated,n:14pt);v(4mm)
  })
  let vals(k)=g(k).split("\n").map(row=>row.split("=")).filter(x=>x.len()>1)
  show:oni-academic-defaults
  set document(title:title,author:people)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  if blind{
    if g("blind_cover")!=""{oni-embed-pdf-pages(g("blind_cover"))}
  }else{
    make-cover()
    bare({
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      align(left,block(width:145pt,values((([分类号：],g("clc")),([密　级：],g("classification")),([学　号：],p("student_id"))))))
      v(33mm);cen([#degree#if not degree.ends-with(d){d}学位论文],n:18pt,w:"bold")
      if g("equivalent")==true{v(8pt);cen([（同等学力）],n:14pt)}
      v(12mm);cen(title,n:22pt,w:"bold");v(1fr)
      cen([学生姓名　#person],n:14pt);v(15pt);cen([指导教师　#p("advisor")],n:14pt);v(1fr)
      cen(school,n:16pt,w:"bold");v(10pt);cen(dated,n:14pt);v(12mm)
    })
    if g("title_en")!=""{bare({
      let f=latin-serif
      v(25mm);cen([A Thesis Submitted in Fulfillment of the Requirements],n:14pt,font:f)
      if g("degree_en")!=""{cen([for the Degree of #g("degree_en")],n:14pt,font:f)}
      v(20pt);cen(g("title_en"),n:18pt,font:f,w:"bold");v(1fr)
      cen([Submitted by],n:14pt,font:f);v(9pt);cen(p("author_en"),n:14pt,font:f)
      v(25pt);cen([Supervised by],n:14pt,font:f);v(9pt);cen(p("advisor_en"),n:14pt,font:f);v(1fr)
      cen([Jiangsu University of Science and Technology],n:14pt,font:f);v(10pt);cen(g("date_en"),n:14pt,font:f);v(12mm)
    })}
    if p("declarations")!=""{oni-embed-pdf-pages(p("declarations"),pages:(1,2))}
  }
  let hn(..ns)={
    let ix=ns.pos()
    if ix.len()==1{[第 #ix.first() 章]}else{numbering("1.1",..ix)}
  }
  let prefix(it)=if it.numbering!=none{context numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
  let alternate=state("just-alternative-titles",())
  let sec(t,n:16pt,shown:true,english:none,source:none,num-style:none)={
    if shown and english!=none{alternate.update(x=>x+((t,english),))}
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:23pt,cen(if h.numbering==none{h.body}else{context [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]},n:n,font:hei,w:"bold"))
    keep-label(source,heading(t,numbering:num-style,outlined:shown))
  }
  let marker(m)=query(m).first().location().page()
  let hdr(m)=context{
    let at=here().page()
    let base=marker(m)
    let hd=query(heading.where(level:1)).filter(x=>x.location().page()>=base and x.location().page()<=at).at(-1,default:none)
    let label=if calc.even(at - base + 1){if blind{thesis}else{[#school#degree#if not degree.ends-with(d){d}学位论文]}}else if hd==none{[]}else{[#prefix(hd)#h(.65em)#hd.body]}
    block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(label,n:9pt))
  }
  let fl(form)=context cen(if form=="I"{counter(page).display(form)}else{[－ #counter(page).display(form) －]},n:10.5pt,font:latin-serif)
  let tags=(摘要:"Chinese Abstract",Abstract:"English Abstract",参考文献:"References",附录:"Appendix",致谢:"Acknowledgements",结论:"Conclusion",注释表:"Nomenclature",索引:"Index",个人简历:"Curriculum Vitae",攻读学位期间发表的学术论文:"Publications during Graduate Study")
  let lookup(field,no,fallback)={
    let entry=vals(field).find(x=>x.first()==no)
    if entry==none{fallback}else{entry.slice(1).join("=")}
  }
  let chapter-key(h)=if h.numbering==none{""}else{numbering("1.1",..counter(heading).at(h.location()))}
  let pages(form,marker)=context{
    let base=query(marker).first().location().page()
    for it in query(heading).filter(h=>h.level<=3 and h.outlined){
      let loc=it.location();let number=counter(page).at(loc).first()
      let k=chapter-key(it)
      let plain=it.body.at("text",default:"")
      let fallback=if form=="en"{tags.at(plain,default:it.body)}else{it.body}
      let alias=alternate.final().find(z=>z.first()==it.body)
      let english=if alias==none{fallback}else{alias.last()}
      let head=if form=="en"{lookup("title_translations",k,english)}else{it.body}
      let num=if form=="en" and k!="" and it.level==1{[Chapter #k]}else{prefix(it)}
      let cell=[#if k!=""{[#num#h(.65em)]}#head]
      block(width:100%,breakable:false,below:8pt,link(loc,[
        #h((it.level - 1)*12pt)#rp(cell,n:12pt,font:if it.level==1{hei}else{face})
        #h(.4em)#box(width:1fr,repeat[.])#h(.4em)
        #rp(numbering(if loc.page() < base{"I"}else{"1"},number),font:latin-serif)
      ]))
    }
  }
  let bucket(l)={
    let app=query(<just-appendix>).filter(v=>v.location().page()<=l.page()).len()
    if app>0{(a:true,n:app)}else{
      let q=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()<=l.page()).at(-1,default:none)
      (a:false,n:if q==none{1}else{counter(heading).at(q.location()).first()})
    }
  }
  let en-list(sel,field,label)=context{
    let fig=query(sel).filter(f=>f.caption!=none)
    for (i,f) in fig.enumerate(){
      let c=bucket(f.location())
      let ordinal=fig.slice(0,i+1).filter(x=>bucket(x.location())==c).len()
      let n=(if c.a{"附"}else{""})+str(c.n)+"."+str(ordinal)
      let en=lookup(field,n,f.caption.body)
      let loc=f.location();let text-no=counter(page).at(loc).first()
      block(width:100%,below:6pt,link(loc,[#label #n #en #box(width:1fr,repeat[.]) #text-no]))
    }
  }
  let chunks=s("body").at("children",default:(s("body"),))
  let has-front=s("abstract")!=[] or s("abstract-en")!=[] or chunks.any(x=>x.func()==heading)
  let fi=figure.where(kind:image)
  let ta=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  if has-front{
    set page(..paper,header:hdr(<just-front>),header-ascent:7mm,footer:fl("I"),footer-descent:4mm,numbering:none)
    counter(page).update(1);[#metadata(none)<just-front>]
    if s("abstract")!=[]{sec([摘要],n:16pt);s("abstract")
      if meta.keywords_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);[#rp([关键词],font:hei,w:"bold")　#meta.keywords_list.join("；")]})};br()}
    if s("abstract-en")!=[]{{set text(font:latin-serif);sec([Abstract]);s("abstract-en")
      if meta.keywords_en_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);[#strong[Keywords]　#meta.keywords_en_list.join("; ")]})}};br()}
    sec([目　录],shown:false);pages("zh",<just-main>);br()
    sec([Contents],shown:false);pages("en",<just-main>);br()
    if g("lists")==true{
      sec([插图清单],shown:false);outline(title:none,target:fi);br()
      sec([List of Figures],shown:false);en-list(fi,"figure_translations",[Fig.]);br()
      sec([附表清单],shown:false);outline(title:none,target:ta);br()
      sec([List of Tables],shown:false);en-list(ta,"table_translations",[Table]);br()
    }
    if s("symbols")!=[]{sec([注释表]);s("symbols");br()}
  }
  set page(..paper,header:hdr(<just-main>),header-ascent:7mm,footer:fl("1"),footer-descent:4mm,numbering:none)
  counter(page).update(1);[#metadata(none)<just-main>];counter(heading).update(0)
  set heading(numbering:hn)
  show heading:it=>{
    let level=it.level
    let gap=(30pt,20pt,10pt).at(calc.min(3,level)-1)
    let sz=(15pt,14pt,12pt).at(calc.min(3,level)-1)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    block(width:100%,sticky:true,above:gap,below:gap,
      align(if level==1{center}else{left},rp([#prefix(it)#h(.65em)#it.body],n:sz,font:hei,w:"bold")))
  }
  let num(sel,n)=context {
    let q=query(sel).filter(e=>e.numbering!=none).slice(0,n)
    let loc=q.at(-1,default:none)
    if loc==none{[1.#n]}else{let c=bucket(loc.location());[#if c.a{[附]}#c.n.#q.filter(e=>bucket(e.location())==c).len()]}
  }
  set math.equation(numbering:n=>[(#num(eq,n))],supplement:[式],number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>num(fi,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>num(ta,n))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):it=>if it.body.func()==align{it}else{context cen([Fig. #c.counter.display(c.numbering) #it.body],n:10.5pt,font:latin-serif);parbreak()}
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):f=>{
    let ch=f.body.at("children",default:())
    let bil=f.caption!=none and ch.len()==2 and ch.first().func()==table
    show block.where(above:.35em):z=>if not bil or z.body.func()==align{z}
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){t}else{
        let n=hd.children.len()
        let eng=table.cell(colspan:n,inset:0pt,if bil{context if here().page()==f.location().page(){
          show block.where(above:.35em):z=>if z.body.func()!=align{context cen([Table #f.caption.counter.display(f.numbering) #z.body],n:10.5pt,font:latin-serif)}
          ch.last()
        }})
        let resume=table.cell(colspan:n,inset:0pt,context if f.caption!=none and here().page()>f.location().page(){
          block(width:100%,inset:(bottom:5pt),cen([表 #f.caption.counter.display(f.numbering)（续） #f.caption.body],n:10.5pt))
        })
        table(columns:t.columns,table.header(eng,resume,table.hline(stroke:.9pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.9pt))
      }
    }
    f
  }
  for x in chunks{
    if x.func()==heading and x.at("depth",default:x.at("level",default:1))==1{br()}
    x
  }
  if slots.bibliography not in (none,[],[ ]){
    br();sec([参考文献])
    set text(font:face,size:10.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,hanging-indent:18pt,leading:6pt,spacing:6pt,justify:false)
    {slots.at("bib_manual", default: none)}
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:3pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  let ap=s("appendix")
  if ap!=[]{
    let ix=ap.at("children",default:(ap,));let count=0
    let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
    let k=ix.position(root)
    let ix=if k==none{(heading([]),)+ix}else if k>0{
      let pre=ix.slice(0,k)
      let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
      anchor+(ix.at(k),)+pre+ix.slice(k+1)
    }else{ix}
    for e in ix{
      if root(e){
        count+=1;br();[#metadata(none)<just-appendix>]
        let a=[Appendix #numbering("A",count) #lookup("title_translations","A"+str(count),e.body)]
        counter(heading).update(count - 1)
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        sec(e.body,english:a,source:e,num-style:n=>[附录 #numbering("A",n)])
        counter(heading).update((count,0))
      }else{set heading(numbering:"A.1");show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(count,1),n));show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(count,1),n));set math.equation(numbering:n=>[(#numbering("A.1",calc.max(count,1),n))]);e}
    }
  }
  if blind and s("publications-blind")!=[]{br();sec([攻读学位期间发表的学术论文]);s("publications-blind")}
  if not blind and s("publications")!=[]{br();sec([攻读学位期间发表的学术论文]);s("publications")}
  if not blind and s("acknowledgements")!=[]{br();sec([致谢]);s("acknowledgements")}
  if s("index")!=[]{br();sec([索引]);s("index")}
  if not blind and g("equivalent")!=true and s("biography")!=[]{block(width:100%,above:6pt,below:6pt,[个人简历仅在同等学力学位论文版式中输出；适用时请选择同等学力。])}
  if not blind and g("equivalent")==true and s("biography")!=[]{br();sec([个人简历]);s("biography")}
  if not blind and g("spine")==true{bare({align(center,rotate(90deg,origin:center,[
    #rp(title,n:14pt) #h(2em) #rp(person,n:14pt) #h(2em) #rp(school,n:14pt)
  ]))})}
}
