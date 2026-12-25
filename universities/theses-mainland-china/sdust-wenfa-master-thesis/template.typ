#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:""); let blind=meta.is_blind; let p(k)=if blind{""}else{g(k)}; let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join("、"); let face=(..latin-serif,..zh-serif); let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:(top:25mm,bottom:20mm,inside:30mm,outside:20mm)); let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let br()=pagebreak(weak:true); let root(x)=x.func()==heading and x.depth==1; let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(c,n:18pt,font:zh-sans,w:"bold")=align(center,{set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:5pt);text([#c],font:font,size:n,weight:w)})
  let folio(fmt)=context cen(counter(page).display(fmt),n:10.5pt,font:latin-serif,w:"regular")
  let linebox(v)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt,x:3pt),text([#v],font:face,size:14pt))
  let rowfields(xs)=grid(columns:(auto,1fr),column-gutter:5pt,row-gutter:9pt,..xs.map(((k,v))=>(text(k,font:face,size:14pt),linebox(v))).flatten())
  let signed(k,cb)=if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}else{leaf(cb)}; let title-en=g("title_en"); let chosen=g("degree")
  let kind=if chosen in ("法律硕士","公共管理硕士"){chosen}else{"法学硕士"}; let degree=[#kind#[]学位论文]; let clc=if g("clc")!=""{g("clc")}else if kind=="公共管理硕士"{"C93"}else{"D9"}
  let udc=if g("udc")!=""{g("udc")}else if kind=="公共管理硕士"{"35"}else{"34"}; let secrecy=if g("secrecy")==""{"公开"}else{g("secrecy")}
  let academy=if g("academy")==""{"文法学院"}else{g("academy")}
  show:oni-academic-defaults
  set document(title:meta.title,author:names); set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    box(width:30mm,height:30mm,clip:true,place(top+left,dx:-6.5mm,dy:-6mm,image("sdustlogo.png",width:43.5mm)))
    v(7mm);cen(degree,n:18pt,font:zh-kai); v(15mm); cen(meta.title,n:22pt,font:black);v(10pt)
    if title-en!=""{cen(title-en,n:18pt,font:latin-serif,w:"regular")}
    v(1fr)
    if not blind{
      if author not in (none, ""){cen([作　者 #author],n:16pt,font:face,w:"regular")}
      if p("advisor")!=""{v(8pt);cen([导　师 #p("advisor") #p("advisor_rank")],n:16pt,font:face,w:"regular")}
    }
    v(1fr);cen([山东科技大学],n:18pt,font:zh-kai,w:"regular")
    v(8pt);cen(g("date"),n:18pt,font:zh-kai,w:"regular");v(10mm)
  })
  leaf({
    grid(columns:(1fr,1fr),column-gutter:14pt,
      rowfields((("中图分类号",clc),("UDC",udc))),
      rowfields((("学校代码","10424"),("密　级",secrecy))))
    v(14mm);cen([山东科技大学],n:42pt,font:zh-kai)
    v(8pt);cen(degree,n:26pt,font:zh-kai,w:"regular")
    v(14mm);cen(meta.title,n:18pt,font:black)
    if title-en!=""{v(8pt);cen(title-en,n:16pt,font:latin-serif,w:"regular")}
    v(1fr)
    grid(columns:(1fr,1fr),column-gutter:10pt,
      rowfields((("作　者",author),("导　师",p("advisor")),("申请学位",kind),("学科（类别）",g("major")),("答辩日期",p("defense_date")))),
      rowfields((("入学时间",p("admission")),("职　称",p("advisor_rank")),("所在学院",academy),
        ("方向（领域）",if kind=="法学硕士"{g("direction")}else{""}),("提交日期",p("date")))))
    v(1fr)
  })
  leaf({
    v(19mm);cen([Shandong University of Science and Technology],n:19pt,font:latin-serif)
    v(12mm)
    if title-en!=""{cen(title-en,n:18pt,font:latin-serif)}
    v(1fr)
    cen([A Thesis Submitted for the Degree of],n:14pt,font:latin-serif,w:"regular")
    v(8pt)
    cen(if kind=="公共管理硕士"{[Master of Public Administration]}else if kind=="法律硕士"{[Juris Master]}else{[Master of Law]},n:16pt,font:latin-serif)
    v(16pt)
    if not blind{
      if p("author_en")!="" or author not in (none, ""){cen([By #if p("author_en")==""{author}else{p("author_en")}],n:14pt,font:latin-serif,w:"regular")}
      if p("advisor_en")!=""{v(8pt);cen([Supervisor: #p("advisor_en")],n:14pt,font:latin-serif,w:"regular")}
    }
    v(1fr);cen(g("date_en"),n:14pt,font:latin-serif,w:"regular");v(17mm)
  })
  if not blind{
    signed("authorization_pdf",{
      cen([学位论文使用授权声明]);v(16pt);set text(font:zh-kai,size:12pt)
      [本人完全了解山东科技大学有关保留、使用学位论文的规定，同意本人所撰写的学位论文的使用授权按照学校的管理规定处理。]
      parbreak()
      [作为申请学位的条件之一，学校有权保留学位论文并向国家有关部门或其指定机构送交论文的电子版和纸质版；有权将学位论文的全部或部分内容编入有关数据库发表，并可以以电子、网络及其他数字媒体形式公开出版；允许学校档案馆和图书馆保留学位论文的纸质版和电子版，可以使用影印、缩印或扫描等复制手段保存和汇编学位论文；为教学和科研目的，学校档案馆和图书馆可以将公开的学位论文作为资料在档案馆、图书馆等场所或在校园网上供校内师生阅读、浏览。]
      parbreak();[（保密的学位论文在解密后适用本授权）];v(24pt)
      grid(columns:(1fr,1fr),[作者签名：],[导师签名：],[日　期：　　　年　月　日],[日　期：　　　年　月　日])
    })
    signed("declaration_pdf",{
      cen([学位论文原创性声明]);v(16pt);set text(font:zh-kai,size:12pt)
      [本人呈交给山东科技大学的学位论文，除所列参考文献和世所公认的文献外，全部是本人攻读学位期间在导师指导下的研究成果。除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      parbreak();[若有不实之处，本人愿意承担相关法律责任。];v(24pt)
      align(right,[学位论文作者签名：　　　　　　#linebreak()年　　月　　日])
    })
    signed("review_pdf",{
      cen([学位论文审查认定书]);v(16pt);set text(font:zh-kai,size:12pt)
      [研究生　　　在规定的学习年限内，按照培养方案及个人培养计划，完成了课程学习，成绩合格，修满规定学分；在我的指导下完成本学位论文，论文中的观点、数据、表述和结构为我所认同，论文撰写格式符合学校的相关规定，同意将本论文作为申请学位论文。]
      v(36pt);align(right,[导师签名：　　　　　　　#linebreak()日　期：　　　　　　　])
    })
  }
  let content=nodes(slots.body); let eng=g("toc_en").split("|"); let mark(h,e)=[#metadata((h,e))<sdust-heading>]; let section(a,e,c,listed:true)={
    br();mark(a,e);heading(a,numbering:none,outlined:listed);c
  }
  set page(..sheet,header:none,footer:folio("I"),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  let kw(k,x,sep)=if x.len()>0{v(8pt);[ #strong(k)#x.join(sep)]}
  if "abstract" in slots{cen([摘　要],font:black);v(9pt);slots.abstract;kw([关键词：],meta.keywords_list,"、");br()}
  if "abstract-en" in slots{
    cen([Abstract],font:latin-serif);v(9pt);set text(lang:"en");slots.at("abstract-en")
    kw([Keywords: ],meta.keywords_en_list,"; ");br()
  }
  let folio-at(l)=context numbering("1",..counter(page).at(l)); let trans(el)=context{
    let here-el=el.location(); let labels=query(<sdust-heading>).filter(x=>x.value.first()==el.body and x.location().page()<=here-el.page())
    let found=labels.last(default:none)
    if found!=none{found.value.last()}else{el.body}
  }
  let lists=g("lists")==true; let toc(en:false)={
    br();cen(if en{[Contents]}else{[目　录]},font:if en{latin-serif}else{zh-sans});v(17pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:3pt)
    show outline.entry:x=>{
      let level=x.level; set text(font:if en{latin-serif}else if level==1{black}else{face},size:12pt,weight:if level==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      block(above:if level==1{6pt}else{0pt},below:if level==1{6pt}else{0pt},
        link(x.element.location(),pad(left:(level - 1)*2em,[
          #if x.prefix()!=none{x.prefix();h(.6em)}
          #if en{trans(x.element)}else{x.body()}#h(.3em)#box(width:1fr,x.fill)#h(.3em)#folio-at(x.element.location())
        ])))
    }
    outline(title:none,depth:3,indent:1em)
  }
  if content.any(root){
    set page(..sheet,header:none,footer:folio("1"),footer-descent:5mm,numbering:none)
    counter(page).update(1);toc();toc(en:true);br()
  }
  let en-title(x)={
    let found=query(<sdust-heading>).filter(y=>y.value.first()==x.body and y.location().page()<=x.location().page()).last(default:none)
    if found!=none{found.value.last()}else{none}
  }
  let first=content.find(root); let start-at-zero=first!=none and first.body in ([引言],[绪论],[导论]); let ns(..a)={
    let n=a.pos();numbering("1.1",..((n.first() - if start-at-zero{1}else{0},)+n.slice(1)))
  }
  show heading:x=>context{
    let k=x.level;let pts=(18pt,15pt,14pt,12pt).at(k - 1,default:12pt); let title=x.body
    let number=if x.numbering==none{[]}else{[#numbering(ns,..counter(heading).at(x.location()))#h(1em)]}
    let en=if x.numbering!=none and k<=2{en-title(x)}else{[]}; set text(font:black,weight:"bold",size:pts)
    set par(first-line-indent:0pt,leading:calc.max(0pt,20pt - pts),spacing:calc.max(0pt,20pt - pts),justify:false)
    block(width:100%,above:pts/2,below:if x.numbering==none{0pt}else{pts/2},sticky:true,
      align(if x.numbering==none{center}else{left},[
        #number#title
        #if en not in (none,[],"") and en!=title{
          if k==1{linebreak();text(en,font:latin-serif,size:pts,weight:"bold")}
          else{h(.5em);[(#text(en,font:latin-serif,size:pts,weight:"regular"))]}
        }
      ]))
  }
  // A printed appendix heading has two lines; a reference is a single inline label.
  let inline-heading(c)=if c.func()==linebreak{[ ]}else if c.has("children"){c.children.map(inline-heading).join()}else{c}
  show ref.where(supplement:auto,form:"normal"): it=>context{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==none and e.body.has("children") and e.body.children.any(c=>c.func()==linebreak) {
      link(it.target,inline-heading(e.body))
    }else{it}
  }
  let list-lines(k)=context{
    let figs=query(figure.where(kind:k)).filter(f=>f.caption!=none); let es=query(<sdust-caption-en>); let ctr=counter(figure.where(kind:k))
    let row(f,c,prefix)={
      let l=f.location()
      (link(l,[#prefix#h(.4em)#numbering(f.numbering,..ctr.at(l))]),link(l,c),link(l,folio-at(l)))
    }
    let rows=figs.map(f=>{
      let e=es.find(x=>x.value.first()==f.location()); let cn=row(f,f.caption.body,if k==table{[表]}else{[图]})
      cn + if e!=none{row(f,e.value.last(),if k==table{[Table]}else{[Fig.]})}else{()}
    }).flatten()
    table(columns:(55pt,1fr,36pt),stroke:none,inset:(x:4pt,y:4pt),
      table.header(if k==table{[表序号]}else{[图序号]},if k==table{[表名称]}else{[图名称]},[页码]),..rows)
  }
  if lists or "symbols" in slots{
    set page(..sheet,header:none,footer:folio("1"),footer-descent:5mm,numbering:none)
    counter(page).update(1)
    if lists{
      context if query(figure.where(kind:image)).len()>0{section([图清单],[List of Figures],list-lines(image))}
      context if query(figure.where(kind:table)).len()>0{section([表清单],[List of Tables],list-lines(table))}
    }
    if "symbols" in slots{section([变量注释表],[List of Variables],slots.symbols)}
    br()
  }
  let manuscript-head=context{
    let hs=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page() and h.numbering!=none); let x=hs.last(default:none)
    let label=if x==none{[]}else{[#numbering(ns,..counter(heading).at(x.location()))#[]. #x.body]}
    grid(columns:(57%,43%),align:(left+top,right+top),
      text([山东科技大学#degree],font:face,size:10.5pt),text(label,font:face,size:10.5pt))
  }
  set page(..sheet,header:none,footer:none,numbering:none)
  pagebreak(to:"odd",weak:true)
  set page(..sheet,header:manuscript-head,header-ascent:7mm,footer:folio("1"),footer-descent:5mm,numbering:none)
  counter(page).update(1);[#metadata(none)<sdust-main-start>]
  set heading(numbering:ns)
  counter(heading).update(0)
  set figure(gap:6pt);set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let translated(f,c,prefix)=context{
    [#metadata((f.location(),c))<sdust-caption-en>]
    cen([#prefix#h(.35em)#f.caption.counter.display(f.numbering)#h(1em)#c],n:10.5pt,font:latin-serif,w:"regular")
  }
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):b=>if f.caption!=none and b.body.func()!=align{
      let first=b.body.at("children",default:(b.body,)).first().at("text",default:"")
      if first.starts-with("("){b}else{translated(f,b.body,[Fig.])}
    }else{b}
    block(above:7pt,below:9pt,f)
  }
  show figure.where(kind:table):f=>context{
    let cs=f.body.at("children",default:()); let n=if f.caption==none{[]}else{f.caption.counter.display(f.numbering)}
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let k=h.children.len()
        let repeat=table.cell(colspan:k,inset:0pt,context if here().page()>f.location().page(){block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #n（续）],n:10.5pt,font:face,w:"regular"))})
        table(columns:(1fr,)*k,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1.2pt))
      }else{t}
    }
    if f.caption!=none and cs.len()==2 and cs.first().func()==table{
      block(breakable:true,above:7pt,below:8pt,{
        f.caption
        {show block.where(above:.35em):b=>if b.body.func()!=align{translated(f,b.body,[Table])};cs.last()}
        v(4pt);cs.first()
        {show block:b=>if b.body.func()==align{b};cs.last()}
      })
    }else{block(breakable:true,above:7pt,below:8pt,f)}
  }
  show figure.where(kind:"proof"):f=>block(above:4pt,below:5pt,f)
  show figure.where(kind:"algorithm"):f=>{
    show line:l=>block(above:2pt,below:2pt,l)
    block(above:6pt,below:5pt,f)
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set footnote(numbering:n=>context{
    let all=query(footnote); let x=all.at(n - 1,default:none)
    let j=if x==none{n}else{all.slice(0,calc.min(n,all.len())).filter(a=>a.location().page()==x.location().page()).len()}
    if j<=20{str.from-unicode(0x245f+j)}else if j<=35{str.from-unicode(0x3250+j - 20)}else{numbering("(1)",j)}
  })
  set footnote.entry(gap:1em)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let emit(k,x)={
    let num(n)=[#k.#n]; set figure(numbering:num); set math.equation(numbering:n=>[(#num(n))])
    x
  }
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let missing=slots.bib_entries.filter(x=>x.type in ("legislation","bill") or x.key in g("exclude_bib_keys").split(","))
    .filter(x=>x.at("target",default:none)!=none).map(x=>label(x.target))
  show link:x=>if x.dest in missing{x.body}else{x}
  let i=0;let j=0
  for x in content{
    if x.func()==heading{
      if root(x){br();i+=1;reset()}
      let tx=eng.at(j,default:"")
      if tx!=""{mark(x.body,tx)};j+=1
    }
    emit(str(calc.max(0,i - if start-at-zero{1}else{0})),x)
  }
  br()
  set page(..sheet,header:none,footer:folio("1"),footer-descent:5mm,numbering:none); let omit=g("exclude_bib_keys").split(",")
  let entries=slots.bib_entries.filter(x=>x.type not in ("legislation","bill") and x.key not in omit).sorted(key:x=>x.at("order",default:x.index))
  let ordered=entries.filter(x=>x.lang=="zh")+entries.filter(x=>x.lang!="zh")
  if ordered.len()>0 or slots.at("bib_manual", default: none) not in (none,[],[ ]){
    let data=ordered.enumerate().map(((j,x))=>x+(label:[\[#(j + 1)\]],))
    section([参考文献],[References],render-bib(slots.at("bib_manual", default: none)+if data.len()>0{oni-bib-default(mode:"grid",entries:data,leading:9.5pt,entry-spacing:9.5pt)}else{[]},
      size:10.5pt,leading:9.5pt,entry-spacing:9.5pt))
  }
  if "appendix" in slots{
    let a=0; let xs=nodes(slots.appendix);if not xs.any(root){br();reset();heading([附录 A],numbering:none)}
    let first=xs.position(root)
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        a+=1;br();let n=numbering("A",a);reset()
        let prefix=if idx==first{xs.slice(0,idx)}else{()};if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        let name=x.body
        // Authors may include the appendix prefix themselves. Apply the official prefix only once.
        if name.func()==text and name.has("text"){
          name=text(name.text.replace(regex("^附[录錄]\s*[A-ZＡ-Ｚ0-9一二三四五六七八九十]+[：:、.．\s　]*"),""))
        }
        let title=[附录 #n#linebreak()#name];mark(title,[Appendix #n]); let h=heading(title,numbering:none);let tag=x.at("label",default:none)
        if tag==none{h}else{[#h#tag]};for y in prefix{emit(n,y)}
      }else{emit(numbering("A",calc.max(1,a)),x)}
    }
  }
  if not blind{
    if "biography" in slots or "publications" in slots{
      section([作者简历],[Author’s Resume],{
        slots.at("biography",default:[])
        if "publications" in slots{v(8pt);text([攻读学位期间取得的学术成果],font:black,size:14pt);slots.publications}
      })
    }
    if "acknowledgements" in slots{section([致谢],[Acknowledgements],text(slots.acknowledgements,font:zh-kai))}
    let labels=("关键词","密级","中图分类号","UDC","论文资助","学位授予单位名称","学位授予单位代码","学位类别","学位级别",
      "论文题名","并列题名","论文语种","作者姓名","学号","培养单位名称","培养单位代码","培养单位地址","邮编",
      "学科专业","研究方向","学制","学位授予年","论文提交日期","导师姓名","职称","评阅人","答辩委员会主席","答辩委员会成员",
      "电子版论文提交格式","电子版论文出版（发布）者","电子版论文出版（发布）地","权限声明","论文总页数")
    let vals=(meta.keywords_list.join("；"),secrecy,clc,udc,g("funding"),"山东科技大学","10424",kind,"硕士",
      meta.title,title-en,"中文",author,g("student_id"),academy,g("academy_code"),g("academy_address"),g("postcode"),
      g("major"),g("direction"),g("duration"),g("award_year"),g("date"),g("advisor"),g("advisor_rank"),g("reviewer"),g("chair"),g("committee"),
      "application/pdf",g("publisher"),g("publication_place"),g("rights"),context str(query(<sdust-last-page>).last().location().page()))
    let cells=labels.enumerate().map(((i,k))=>(str(i+1),k,vals.at(i))).flatten()
    section([学位论文数据集],[Thesis Dataset],{
      show table:set text(font:face,size:9pt)
      table(columns:(36pt,40%,1fr),stroke:.4pt,inset:(left:4pt,right:4pt,top:2pt,bottom:6pt),
        table.header([序号],[项目],[内容]),..cells)
    })
  }
  [#metadata(none)<sdust-last-page>]
}
