#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let get(k)={let x=meta.at(k,default:"");if x == none{""}else{x}}
  let private(k)=if blind{""}else{get(k)}
  let people=if blind{()}else{meta.authors.map(a=>a.name)}
  let use(k)={let x=slots.at(k,default:[]);if x == none{[]}else{x}}
  let pro=get("track") == "professional"
  let degree=if pro{[专业学位硕士学位论文]}else{[硕士学位论文]}
  let next()=pagebreak(weak:true)
  let title(c,sz:16pt,f:zh-sans)=block(width:100%,above:0pt,below:0pt,sticky:true,align(center,text(font:f,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt,c)))
  set document(title:meta.title,author:people)
  set page(paper:"a4",margin:(x:2.6cm,top:3cm,bottom:2.5cm),header:none,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:true,first-line-indent:(amount:2em,all:true))
  let fit-field(c,w,f:zh-serif,s:14pt)=block(width:w,above:0pt,below:0pt,stroke:(bottom:.55pt),text(font:f,size:s,top-edge:s,bottom-edge:0pt,c))
  let row(k,c,fs:14pt)=grid(columns:(106pt,1fr),align:bottom,text(size:fs,k),fit-field(c,225pt,s:fs))
  let code=en=>grid(columns:(1fr,1fr),column-gutter:22pt,row-gutter:16pt,
    [#(if en{[CLC Number:]}else{[分 类 号]}) #get("classification")],[#(if en{[Confidentiality:]}else{[密　级]}) #get("security")],
    [#(if en{[Institution Code:]}else{[单位代号]}) 10256],[#(if en{[Student ID:]}else{[学　号]}) #private("student_id")])
  let front(cover:false,en:false)={
    set par(first-line-indent:0pt,justify:false)
    code(en)
    if cover {
      v(68pt)
      pad(left:if pro{29.25pt}else{0pt},image("wordmark.png",width:154.65pt))
      v(if pro{16pt}else{24pt})
      title(degree,sz:if pro{26pt}else{36pt})
      v(10pt)
      title(if pro{[MASTER THESIS FOR PROFESSIONAL DEGREE]}else{[Dissertation for Master’s Degree]},sz:if pro{15pt}else{21.96pt},f:latin-serif)
    } else {
      v(if pro{92pt}else{100pt})
      title(if en{[Shanghai University of Electric Power]}else{if pro{[上海电力大学]}else{[上海电力大学硕士学位论文]}},sz:24pt,f:if en{latin-serif}else{zh-sans})
      if pro or en {v(7pt);title(if en{[Master’s Degree Thesis]}else{degree},sz:24pt,f:if en{latin-serif}else{zh-sans})}
    }
    v(if cover{if pro{80pt}else{82pt}}else{101pt})
    let topic=title(if en{get("english_title")}else{meta.title},sz:22pt,f:if en{latin-serif}else{zh-sans})
    context {
      let h=measure(topic,width:158mm).height
      topic
      v(calc.max(32pt,(if cover{if pro{88pt}else{104pt}}else{111pt}) - calc.max(0pt,h - 22pt)))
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
      align(center,text(font:zh-serif,size:10.5pt,if calc.even(n){[上海电力大学硕士学位论文]}else{q.last().value}))
      v(2pt);line(length:100%,stroke:1pt);v(1.8pt);line(length:100%,stroke:1pt)
    }
  }
  {
    set page(footer:folio("I"),footer-descent:16.5%)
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
    [#metadata([目录])<shiep-running>];v(45pt);title([目　　录]);v(30pt)
    {set par(first-line-indent:0pt);outline(title:none,depth:3,indent:12pt)}
  }
  next()
  set page(header:tail-header,header-ascent:11%,footer:folio("1"),footer-descent:16.5%)
  counter(page).update(1);counter(heading).update(0)
  let chap=counter("shiep-chapter")
  let fig-num(n)=numbering("1-1",calc.max(chap.get().first(),1),n)
  let eq-num(n)=text(size:10.5pt,[(#fig-num(n))])
  let clear()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  set heading(numbering:(..x)=>{let a=x.pos();if a.len() < 4{numbering("1.1",..a)}else{numbering("(1)",a.last())}})
  show heading: hd=>context {
    let l=hd.level
    let n=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    if l==1 {
      next();[#metadata(hd.body)<shiep-running>]
      if hd.numbering!=none {chap.step();clear()}
      v(45pt);title(n+hd.body);v(30pt)
    } else {
      block(width:100%,above:if l==2{15pt}else{7.5pt},below:if l==2{7.5pt}else{0pt},sticky:true,
        pad(left:if l < 3{0pt}else{24pt},text(font:zh-sans,size:if l==2{15pt}else if l==3{14pt}else{12pt},weight:"bold",n+hd.body)))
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
            let ch=calc.max(1,chap.at(prev.location()).first())
            let tn=counter(figure.where(kind:table)).at(prev.location()).first()
            block(inset:(bottom:5pt),align(center,text(size:10.5pt,[表 #numbering("1-1",ch,tn)（续）])))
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
      clear();marks.join()
      {
        show heading: hd=>{
          next();[#metadata([附录 #n])<shiep-running>]
          v(45pt);title([附录 #n])
          if head!=none {v(15pt);title(head)}
          v(30pt)
        }
        if head!=none{counter(heading).update(n - 1)}
        let h=heading(level:1,numbering:if head==none{none}else{n=>[附录 #n]},supplement:[附录],outlined:true,if head==none{[附录 #n]}else{head})
        if target==none{h}else{[#h#target]}
      }
      counter(heading).update((n,0))
      set heading(numbering:(..xs)=>numbering("1.1",..xs.pos()),supplement:[节])
      let ann(k)=numbering("A-1",n,k)
      set math.equation(numbering:k=>[(#ann(k))])
      show figure.where(kind:image):set figure(numbering:ann)
      show figure.where(kind:table):set figure(numbering:ann)
      show heading:hd=>context {
        let l=hd.level
        let prefix=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
        block(width:100%,above:if l==2{15pt}else{7.5pt},below:if l==2{7.5pt}else{0pt},sticky:true,
          pad(left:if l < 3{0pt}else{24pt},text(font:zh-sans,size:if l==2{15pt}else if l==3{14pt}else{12pt},weight:"bold",prefix+hd.body)))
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
  }
  if not blind and use("acknowledgements") != [] {back([致谢]);use("acknowledgements")}
  if not blind and use("publications") != [] {back([攻读硕士学位期间取得的研究成果]);use("publications")}
}
