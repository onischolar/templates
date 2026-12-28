#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let get(k)={let x=meta.at(k,default:"");if x == none{""}else{x}}
  let private(k)=if blind{""}else{get(k)}
  let people=if blind{()}else{meta.authors.map(a=>a.name)}
  let use(k)={let x=slots.at(k,default:[]);if x == none{[]}else{x}}
  let pro=get("track") == "professional"
  let degree=if pro{[专业学位博士学位论文]}else{[博士学位论文]}
  let plain(c)=if c.func()==text {c.text} else if c.func()==[].func(){c.children.map(plain).join()} else if c==[ ] {" "} else {""}
  let heading-lang(c,en:false)={
    let a=plain(c).split(" | ")
    if a.len() < 2 {c} else {text(if en{a.slice(1).join(" | ")}else{a.first()})}
  }
  let next()=pagebreak(weak:true)
  let title(c,sz:16pt,f:zh-sans)=block(width:100%,above:0pt,below:0pt,sticky:true,align(center,text(font:f,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt,c)))
  set document(title:meta.title,author:people)
  set page(paper:"a4",margin:(x:2.6cm,top:3cm,bottom:2.5cm),header:none,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:2em,all:true))
  let fit-field(c,w,f:zh-serif,s:14pt)=block(width:w,above:0pt,below:0pt,stroke:(bottom:.55pt),text(font:f,size:s,top-edge:s,bottom-edge:0pt,c))
  let row(k,c,fs:14pt)=grid(columns:(106pt,1fr),align:bottom,text(size:fs,k),fit-field(c,225pt,s:fs))
  let code(en)={
    let key(k,c)=grid(columns:(if en{87pt}else{55pt},1fr),align:bottom,k,fit-field(c,101pt,s:12pt))
    pad(left:10pt,grid(columns:(1fr,1fr),column-gutter:22pt,row-gutter:16pt,
      key(if en{[CLC Number:]}else{[分 类 号]},get("classification")),
      key(if en{[Confidentiality:]}else{[密　级]},get("security")),
      key(if en{[Institution Code:]}else{[单位代号]},[10256]),
      key(if en{[Student ID:]}else{[学　号]},private("student_id"))))
  }
  let front(cover:false,en:false)={
    set par(first-line-indent:0pt,justify:false)
    code(en)
    if cover {
      v(68pt)
      pad(left:if pro{29.25pt}else{0pt},image("wordmark.png",width:154.65pt))
      v(if pro{16pt}else{24pt})
      title(degree,sz:if pro{26pt}else{36pt})
      v(10pt)
      title(if pro{[DOCTOR THESIS FOR PROFESSIONAL DEGREE]}else{[Dissertation for Doctor’s Degree]},sz:if pro{15pt}else{21.96pt},f:latin-serif)
    } else {
      v(if pro{92pt}else{100pt})
      title(if en{[Shanghai University of Electric Power]}else{if pro{[上海电力大学]}else{[上海电力大学博士学位论文]}},sz:24pt,f:if en{latin-serif}else{zh-sans})
      if pro or en {v(7pt);title(if en{[Doctor’s Degree Thesis]}else{degree},sz:24pt,f:if en{latin-serif}else{zh-sans})}
    }
    v(if cover{if pro{63pt}else{68pt}}else{86pt})
    let topic=block(width:100%,above:0pt,below:0pt,{
      if not en {title(meta.title,sz:22pt)}
      if get("english_title")!="" {
        if not en {v(7pt)}
        title(get("english_title"),sz:22pt,f:latin-serif)
      }
    })
    context {
      let h=measure(topic,width:158mm).height
      topic
      v(calc.max(28pt,(if cover{if pro{114pt}else{116pt}}else{if pro or en{120pt}else{164pt}}) - calc.max(0pt,h - 22pt)))
    }
    pad(left:51pt,{
      let fs=if cover{14pt}else{12pt}
      let rows=if en {
        (([Candidate:],private("english_author")),([Supervisor:],private("english_supervisor")),([Discipline:],get("english_discipline")),([Degree:],get("english_degree")),([Final Date:],get("final_date")))
      } else {
        (([学位申请人：],people.join("、")),([指 导 教 师：],private("supervisor")),(if pro{[专 业 名 称：]}else{[学 科 专 业：]},get("discipline")),([学 位 类 别：],get("degree")),if cover{([所 属 院 系：],get("school"))}else{([论文定稿日期：],get("final_date"))})
      }
      for (k,vv) in rows {row(k,vv,fs:fs);v(if cover{11.5pt}else{14pt})}
    })
    if cover {v(1fr);title(get("date"),sz:14pt,f:zh-serif);v(15pt)}
  }
  front(cover:true)
  next()
  let folio(f)=context align(center,text(font:latin-serif,size:10.5pt,counter(page).display(f)))
  let tail-header=context {
    let n=counter(page).get().first()
    let q=query(<shiep-running>).filter(x=>x.location().page() <= here().page())
    if q.len()>0 {
      align(center,text(font:zh-serif,size:10.5pt,if calc.even(n){[上海电力大学博士学位论文]}else{q.last().value}))
      v(2pt);line(length:100%,stroke:1pt);v(1.8pt);line(length:100%,stroke:1pt)
    }
  }
  {
    set page(numbering:"I",footer:folio("I"),footer-descent:16.5%)
    counter(page).update(1)
    front();next();front(en:true)
    if not blind {
      next();v(102pt);title([上海电力大学学位论文原创性声明],sz:16pt)
      v(74pt)
      {set par(leading:32.1pt,spacing:32.1pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]}
      v(1fr);pad(left:97pt)[学位论文作者签名：];v(35pt);pad(left:97pt)[日期：　年　月　日];v(117pt)
      next();v(199pt);title([上海电力大学学位论文版权使用授权书],sz:16pt)
      v(36pt)
      {set par(leading:21pt,spacing:21pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权上海电力大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]}
      v(18pt);pad(left:31pt)[本学位论文属于　保密□，在　年解密后适用本授权书。];parbreak()
      pad(left:133pt)[不保密□。];v(12pt);pad(left:31pt)[（请在以上方框内打“√”）]
      v(1fr);pad(left:31pt,grid(columns:(1fr,1fr),[学位论文作者签名：],[指导教师签名：]));v(41pt);pad(left:31pt,grid(columns:(1fr,1fr),[日期：　年　月　日],[日期：　年　月　日]));v(12pt)
    }
    if use("abstract") != [] or use("abstract-en") != [] {next()}
    set page(header:tail-header,header-ascent:11%,footer:folio("I"),footer-descent:16.5%)
    let abs(is-en,c,kw)={
      let a=if is-en{[ABSTRACT]}else{[摘　要]}
      [#metadata(a)<shiep-running>];show heading:e=>title(e.body,f:if is-en{latin-serif}else{zh-sans})
      if not is-en or get("english_title") != "" {title(if is-en{upper(get("english_title"))}else{meta.title},f:if is-en{latin-serif}else{zh-sans});v(if is-en{60pt}else{20pt})}
      heading(level:1,numbering:none,outlined:true,a)
      v(if is-en{35pt}else{17.5pt})
      {set text(font:if is-en{latin-serif}else{zh-serif},size:14pt);set par(leading:3.5pt,spacing:3.5pt,first-line-indent:(amount:if is-en{28pt}else{2em},all:true));c}
      if kw.len()>0{v(if is-en{35pt}else{17.5pt});set par(first-line-indent:0pt);text(font:if is-en{latin-serif}else{zh-sans},size:14pt,weight:"bold",if is-en{[KEY WORDS: ]}else{[关键词：]});text(size:14pt,kw.join(if is-en{", "}else{"，"}))}
    }
    if use("abstract") != [] {abs(false,use("abstract"),meta.keywords_list);next()}
    if use("abstract-en") != [] {abs(true,use("abstract-en"),meta.keywords_en_list);next()}
    let toc(en:false)={
      let fixed=("摘　要":"Abstract in Chinese","ABSTRACT":"Abstract","参考文献":"References","致谢":"Acknowledgements",
        "攻读博士学位期间取得的研究成果":"Publications","攻读博士学位期间参加的科研工作":"Research Projects",
        "绪论":"Introduction","结论":"Conclusions","结论与展望":"Conclusions and Future Work")
      set par(first-line-indent:0pt,justify:false)
      show outline.entry: e=>{
        let raw=e.body()
        let k=plain(raw)
        let title=if en {fixed.at(k,default:heading-lang(raw,en:true))}
          else {heading-lang(raw)}
        let prefix=if e.element.numbering==none{none}else if e.element.supplement==[附录]{if en{[Appendix #counter(heading).at(e.element.location()).first()]}else{[附录 #counter(heading).at(e.element.location()).first()]}}else{e.prefix()}
        link(e.element.location(),e.indented(prefix,[
          #title#h(.4em)#box(width:1fr,repeat[·])#h(.4em)#e.page()
        ]))
      }
      outline(title:none,depth:3,indent:12pt)
    }
    [#metadata([目录])<shiep-running>];v(45pt);title([目　　录]);v(30pt);toc()
    next()
    [#metadata([CONTENTS])<shiep-running>];v(45pt);title([CONTENTS],f:latin-serif);v(30pt)
    {set text(font:latin-serif,lang:"en");toc(en:true)}
  }
  next()
  set page(numbering:"1",header:tail-header,header-ascent:11%,footer:folio("1"),footer-descent:16.5%)
  counter(page).update(1);counter(heading).update(0)
  let chap=counter("shiep-doctor-chapter")
  let app=counter("shiep-doctor-appendix")
  let object-index(c,a,n)=if a>0 {numbering("A-1",a,n)}else{numbering("1-1",calc.max(c,1),n)}
  let fig-num(n)=object-index(chap.get().at(0,default:1),app.get().at(0,default:0),n)
  let eq-num(n)=text(size:10.5pt,[(#fig-num(n))])
  let clear()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  set heading(numbering:(..x)=>{let a=x.pos();if a.len() < 4{numbering("1.1",..a)}else{numbering("(1)",a.last())}})
  show heading: hd=>context {
    let l=hd.level
    let body=heading-lang(hd.body)
    let n=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    if l==1 {
      next();[#metadata(body)<shiep-running>]
      if hd.numbering!=none {chap.step();clear()}
      v(45pt);title(n+body);v(30pt)
    } else {
      block(width:100%,above:if l==2{15pt}else{7.5pt},below:if l==2{7.5pt}else{0pt},sticky:true,
        pad(left:if l < 3{0pt}else{24pt},text(font:zh-sans,size:if l==2{15pt}else if l==3{14pt}else{12pt},weight:"bold",n+body)))
    }
  }
  set math.equation(numbering:eq-num,number-align:right+horizon)
  show figure.where(kind:image): paint=>context {
    if paint.placement==none {block(above:7.5pt,below:7.5pt,paint)}
    else{set place(clearance:calc.max(7.5pt,place.clearance.to-absolute()));paint}
  }
  show figure.where(kind:table):set figure(supplement:[表],numbering:fig-num)
  show figure.where(kind:image):set figure(supplement:[图],numbering:fig-num)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table):set block(above:7.5pt,below:7.5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(center)
  let translated(label,f,b)=context {
    let n=numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))
    align(center,text(font:latin-serif,lang:"en",size:10.5pt)[#label #n #h(1em)#b])
  }
  show figure.where(kind:image): f=>{
    if f.caption==none {f} else {
      show block.where(above:.35em): b=>if b.body.func()==align {b} else {
        block(above:2pt,translated([Fig.],f,b.body))
      }
      f
    }
  }
  show figure.where(kind:table): f=>{
    let chunks=f.body.at("children",default:())
    if f.caption!=none and chunks.len()==2 and chunks.first().func()==table {
      show block.where(above:.35em): b=>if b.body.func()==align {b}
      show figure.caption.where(position:top): c=>{
        c
        {show block.where(above:.35em): b=>if b.body.func()!=align {
          block(above:2pt,sticky:true,translated([Table],f,b.body))
        };chunks.last()}
      }
      f
    }else{f}
  }
  let plain-stroke=(x,y)=>none
  show table: tb=>if tb.stroke == plain-stroke{tb}else{context{
    let a=here().position()
    let hdr=tb.children.find(x=>x.func()==table.header)
    if hdr==none {tb} else {
      let notice=context {
        if here().page()>a.page{
          let prev=query(figure.where(kind:table)).filter(e=>{
            let q=e.location().position()
            q.page < a.page or (q.page==a.page and q.y <= a.y)
          }).at(-1,default:none)
          if prev!=none {
            let ch=calc.max(1,chap.at(prev.location()).at(0,default:1))
            let tn=counter(figure.where(kind:table)).at(prev.location()).at(0,default:0)
            let ap=app.at(prev.location()).at(0,default:0)
            align(center,text(size:10.5pt,[表 #object-index(ch,ap,tn)（续）]));v(4pt)
          }
        }
      }
      let header=table.header(table.cell(colspan:tb.columns.len(),inset:0pt,stroke:none,notice),table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.65pt),repeat:true)
      table(columns:tb.columns,inset:tb.inset,align:tb.align,stroke:plain-stroke,header,..tb.children.filter(x=>x!=hdr),table.hline(stroke:1pt))
    }
  }}
  slots.body
  let back(c)=heading(level:1,numbering:none,outlined:true,c)
  if slots.bib_entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    back([参考文献])
    {set par(first-line-indent:2em,hanging-indent:0pt); slots.at("bib_manual", default: none)}
    for e in slots.bib_entries {
      let target=e.at("target",default:none)
      let line=par(first-line-indent:2em,hanging-indent:0pt,[#e.label #e.body])
      if target==none{line}else{[#line#label(target)]}
    }
  }
  if use("appendix") != [] {
    let first=calc.max(1,int(meta.at("appendix_number",default:1)))
    let doc=use("appendix")
    let nodes=if doc.func()==[].func(){doc.children}else{(doc,)}
    let group(n,head,marks,items,target:none)={
      app.update(n);clear();marks.join()
      {
        show heading: e=>{
          next();[#metadata([附录 #n])<shiep-running>]
          v(45pt);title([附录 #n])
          if head!=none {v(15pt);title(heading-lang(head))}
          v(30pt)
        }
        let pair=if head==none{[附录 #n | Appendix #n]}else{head}
        if head!=none{counter(heading).update(n - 1)}
        labeled(heading(level:1,numbering:if head==none{none}else{"1"},supplement:[附录],outlined:true,pair),target:target)
      }
      counter(heading).update((n,0))
      set heading(numbering:(..xs)=>numbering("1.1",..xs.pos()),supplement:[节])
      show heading: e=>context {
        let l=e.level
        let prefix=if e.numbering==none{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
        block(width:100%,above:if l==2{15pt}else{7.5pt},below:if l==2{7.5pt}else{0pt},sticky:true,
          pad(left:if l < 3{0pt}else{24pt},text(font:zh-sans,size:if l==2{15pt}else if l==3{14pt}else{12pt},weight:"bold",prefix+heading-lang(e.body))))
      }
      items.join()
    }
    let head=none
    let target=none
    let marks=()
    let items=()
    let index=first
    let separator(x)=x==[] or x==[ ] or repr(x.func()) in ("context","space","parbreak")
    for e in nodes {
      if e.func()==heading and e.at("depth",default:1)==1 {
        let split=items.len()
        while split>0 and separator(items.at(split - 1)) {split -= 1}
        let tail=items.slice(split)
        let data=items.slice(0,split)
        if head!=none {group(index,head,marks,data,target:target);index += 1;items=()}else{items=data}
        head=e.body;marks=tail;target=e.at("label",default:none)
      }else{items.push(e)}
    }
    group(index,head,marks,items,target:target)
    app.update(0)
  }
  if not blind and use("acknowledgements") != [] {back([致谢]);use("acknowledgements")}
  if not blind and use("publications") != [] {back([攻读博士学位期间取得的研究成果]);use("publications")}
  if not blind and use("research") != [] {back([攻读博士学位期间参加的科研工作]);use("research")}
}
