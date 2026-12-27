#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let get(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let dv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let at(r,i)=r.at(i,default:"")
  let val(s,i)=at(split(s),i)
  let team=if blind {()} else {meta.authors}
  let owner=team.at(0,default:(:))
  let others=team.slice(calc.min(team.len(),1))
  let aff(s)=s.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let school=if dv("school")=="" {aff(owner)} else {dv("school")}
  let br()=pagebreak(weak:true)
  let td(n,x)=table.cell(colspan:n,x)
  let lc(h,x)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),x)
  let hd(s)=block(above:0pt,below:4pt,pad(left:37pt,text(font:zh-sans,size:16pt,s)))
  let check(s,v)=if s==v {[☑]} else {[□]}
  let w(s,width)=context {
    for y in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=y.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)} else {
        let a=""
        for c in t.clusters(){if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c}else{a+=c}}
        text(a)
      }
    }
  }
  set document(title:meta.title,author:team.map(a=>a.name))
  set text(font:zh-serif,size:10.5pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt)
  set page(paper:"a4",margin:(left:66pt,right:45.5pt,top:86pt,bottom:72pt),footer:context {
    if counter(page).get().first()>1 {pad(right:20pt,align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1"))))}
  })
  let cv(f)={
    pad(left:37pt,table(columns:(92pt,109pt,86pt,114pt),inset:4pt,stroke:.55pt,align:center+horizon,lc(26pt,[项目登记号]),[],[项目类别],[]))
    v(127pt*f)
    pad(right:20.1pt,align(center,{
      text(font:zh-serif,weight:"bold",size:26pt)[福州市社会科学规划项目];v(34pt*f)
      text(font:zh-serif,weight:"bold",size:26pt)[申　　请　　书]
    }))
    v(115pt*f)
    pad(left:48pt,right:68pt,{
      set text(font:zh-serif,size:16pt)
      for (a,b) in ((text(tracking:8pt)[项目名称],meta.title),([学 科 分 类],get("discipline")),(text(tracking:4pt)[项目负责人],owner.at("name",default:"")),([负责人所在单位],school),(text(tracking:8pt)[填表日期],dv("submit"))) {
        grid(columns:(136pt,1fr),align:left+bottom,a,block(width:100%,above:0pt,below:0pt,stroke:(bottom:.6pt),inset:(bottom:3pt),if b=="" {box(height:16pt)} else {w(b,221pt)}));v(12pt*f)
      }
    })
    v(58pt*f);pad(right:20pt,align(center,text(font:zh-sans,size:16pt)[福州市社会科学界联合会]))
  }
  context {
    let s=calc.max(0pt,measure(block(width:221pt,text(size:16pt,meta.title))).height - 25pt)+calc.max(0pt,measure(block(width:221pt,text(size:16pt,school))).height - 25pt)
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:483pt,cv(f))).height < 672pt - calc.min(s,95pt) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  if not blind {
    v(50pt);pad(right:20pt,align(center,text(font:zh-serif,weight:"bold",size:22pt)[承　诺]));v(20pt)
    block(width:440pt,above:0pt,below:0pt,{
      set text(font:zh-fangsong,size:16pt);set par(leading:10pt,spacing:10pt)
      [　我承诺对本人填写的各项内容的真实性负责，保证没有知识产权争议。如获准立项，我承诺以本表为有约束力的协议，遵守福州市社会科学界联合会的相关规定，按计划认真开展研究工作，取得预期研究成果。福州市社会科学界联合会有权使用本表所有数据和资料。]
      v(27pt);pad(left:185pt,[申请人（签章）：#linebreak()年　月　日])
    })
    v(72pt)
  }
  pad(right:20pt,align(center,text(font:zh-sans)[填 表 说 明]));v(8pt)
  for a in (
    [一、本表请用计算机如实填写。],
    [二、封面上方项目登记号、项目类别申请人不填，其他栏目请用中文填写，其中“学科分类”填写一级学科名称，“项目名称”一般不加副标题。],
    [三、《数据表》填写注意事项：],
    [1.本表数据将全部录入计算机，申请人必须逐项认真如实填写。],
    [2.有选择项的直接在对应的选项前打√。],
    [3.部分栏目填写说明：],
    [项目名称：应准确、简明反映研究内容，不超过40个汉字（包括标点符号）。],
    [主 题 词：按研究内容确定，不超过3个。],
    [学科分类：填写一级学科名称。跨学科的项目，按主要学科填写。应用对策研究项目须同时在一级学科后用括号注明“应用对策研究”。],
    [通讯地址：详细填写，必须包括街（路）名和门牌号，不能以单位名称代替通讯地址，注意填写邮政编码。],
    [主要参加人：必须真正参加本项目的研究工作，不含项目负责人，不包括科研管理、财务管理、后勤服务等人员，栏目不够可加附页。],
    [预期成果：在对应的选项前打√，只能选择1项。],
  ) {block(above:0pt,below:6.5pt,text(font:zh-fangsong,size:10.5pt,a))}
  br();hd([一、数据表])
  let f=split(dv("profile"))
  let research=get("research")
  table(columns:(59pt,82pt,34pt,29pt,36pt,31pt,23pt,35pt,19pt,135pt),inset:4pt,stroke:.65pt,align:(x,y)=>if x==0 {left+horizon} else {center+horizon},
    lc(45pt,[项目名称]),td(9,w(meta.title,415pt)),
    lc(24pt,[主题词]),td(9,w(get("keywords"),415pt)),
    lc(24pt,[学科分类]),td(9,w(get("discipline"),415pt)),
    lc(24pt,[研究类型]),table.cell(colspan:9,align:left+horizon,[#check("theory",research)基础理论研究　#check("applied",research)应用对策研究　#check("other",research)其他研究]),
    lc(55pt,[负责人姓名]),w(owner.at("name",default:""),73pt),[性别],w(at(f,0),20pt),[民族],td(2,w(at(f,1),45pt)),td(2,[出生日期]),if at(f,2)=="" {[年　月　日]} else {w(at(f,2),126pt)},
    lc(24pt,[行政职务]),w(at(f,3),73pt),td(2,[专业职称]),td(3,w(at(f,4),81pt)),td(2,[研究专长]),w(at(f,5),126pt),
    lc(24pt,[最后学历]),w(at(f,6),73pt),td(2,[最后学位]),td(3,w(at(f,7),81pt)),td(2,[担任导师]),w(at(f,8),126pt),
    table.cell(rowspan:2,[工作单位]),table.cell(colspan:5,rowspan:2,w(aff(owner),203pt)),td(2,lc(24pt,[联系手机])),td(2,w(at(f,9),145pt)),
    td(2,lc(24pt,[电子邮箱])),td(2,w(at(f,10),145pt)),
    lc(24pt,[通讯地址]),td(5,if at(f,11)=="" {[街（路）　号]} else {w(at(f,11),203pt)}),td(2,[邮政编码]),td(2,w(at(f,12),145pt)))
  let row=dv("team").split("\n").filter(a=>a!="").map(split)
  let ds=(24pt,47pt,33pt,54pt,55pt,72pt,45pt,36pt,117pt)
  let count=if others.len()==0 {7} else {others.len()}
  table(columns:ds,inset:4pt,stroke:.65pt,align:center+horizon,
    table.header(repeat:true,table.cell(inset:(x:1pt,y:3pt),[主要#linebreak()参加#linebreak()人]),..([姓名],[性别],[出生年月],[专业职称],[研究专长],[学历],[学位],[工作单位]).map(x=>lc(24pt,x))),
    ..range(count).map(i=>{
      let a=others.at(i,default:(:));let u=row.at(i,default:())
      let d=(a.at("name",default:""),at(u,0),at(u,1),at(u,2),at(u,3),at(u,4),at(u,5),aff(a))
      ([],..d.enumerate().map(((j,s))=>table.cell(breakable:false,if j==0 {lc(23pt,w(s,ds.at(j+1) - 9pt))} else {w(s,ds.at(j+1) - 9pt)})))
    }).flatten())
  let o=get("outcome")
  table(columns:(65pt,250pt,84pt,84pt),inset:4pt,stroke:.65pt,align:center+horizon,
    lc(53pt,[预期成果]),[#check("paper",o)论文　#check("report",o)研究报告　#check("book",o)著作],[字数（单位：千字）],w(get("length"),75pt),
    lc(38pt,[申请经费（单位：万元）]),w(dv("requested"),240pt),[预计完成时间],if get("due")=="" {[年　月　日]} else {w(get("due"),75pt)})
  let area(name,list,content,n)={
    br();hd(name)
    pad(left:-4pt,{
      block(width:488pt,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:true,context {
        let a={for l in list {text(l);parbreak()}}
        let c=if measure(block(width:474pt,content)).height < 1pt {a} else {
          set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
          set par(leading:8pt,spacing:8pt,first-line-indent:2em)
          show heading: set text(size:12pt,font:zh-sans)
          content
        }
        let start=here()
        c;let k=measure(block(width:474pt,c)).height
        context {
          let note-present=query(selector(footnote).after(start).before(here())).len()>0
          if k < n and not note-present {v(n - k)}
          text(size:10.5pt)[（正文请用 11–12 号宋体、行距 20 磅排版，各级标题请用黑体字）]
        }
      })
    })
  }
  let z={slots.at("body",default:[]);if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}}
  area([二、项目设计论证],(
    [本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，突出重点，排版清晰，总字数不超过1500字。以“研究内容”“思路方法”为重点。“参考文献”限10条，以核心文献为主。除“研究基础”填在表三外，本表内容与《活页》内容一致。],
    [1.[选题依据] 国内外相关研究的学术史梳理及研究动态；本项目相对于已有研究的独到学术价值和应用价值等。],
    [2.[研究内容] 本项目的研究对象、总体框架、重点难点、主要目标等。],
    [3.[思路方法] 本项目研究的基本思路、具体研究方法、研究计划及其可行性等。],
    [4.[创新之处] 在学术思想、学术观点、研究方法等方面的特色和创新。],
    [5.[预期成果] 成果形式、使用去向及预期社会效益等。],
    [6.[参考文献] 开展本项目研究的主要中外参考文献。项目负责人的成果不列入参考文献。],
  ),z,594pt)
  if not blind {
    area([三、研究基础和条件保障],(
      [本表参照以下提纲撰写，要求填写内容真实准确。],
      [1.[学术简历] 项目负责人的主要学术简历、学术兼职，在相关研究领域的学术积累和贡献等。],
      [2.[研究基础] 项目负责人前期相关研究成果、核心观点及社会评价（引用、转载、获奖及被采纳情况）等。],
      [3.[承担项目] 负责人承担的各级各类科研项目情况，包括项目名称、资助机构、资助金额、结项情况、研究起止时间等。],
      [4.[条件保障] 完成本项目研究的时间保证、资料设备等科研条件。],
      [前期相关研究成果中的成果名称、成果形式（如论文、专著、研究报告等）、成果数量要与《项目论证》活页相同。活页中不能填写的成果作者、发表刊物或出版社名称、发表或出版时间等信息要在本表中加以注明。与本项目无关的成果不能作为前期成果填写；主持或参加的各类项目不能作为前期成果填写；项目负责人和参加者的成果要分开填写；合作者注明作者排序。],
    ),slots.at("foundation",default:[]),610pt)
    br();hd([四、经费预算])
    let p=dv("expenses")
    let f=("资料费及数据采集费","劳务费","会议及差旅费（含国际合作与交流费）","专家咨询费","设备及印刷出版费","间接费用（40%以内）","其他")
    table(columns:(40pt,113pt,76pt,34pt,134pt,75pt),inset:4pt,stroke:.65pt,align:center+horizon,
      [序号],[经费开支科目],lc(53pt,[金额（元）]),[序号],[经费开支科目],[金额（元）],
      ..range(8).map(i=>if i >= 7 {( [],[],[])} else {(lc(24pt,str(i+1)),f.at(i),w(val(p,i),66pt))}).flatten(),
      [经费账户],td(2,align(left,[账户名称：#w(val(dv("account"),0),139pt)#linebreak()账号：#w(val(dv("account"),1),139pt)#linebreak()开户行：#w(val(dv("account"),2),139pt)])),td(2,[合计]),[#w(dv("totals"),55pt) 元])
    v(27pt);hd([五、项目负责人所在单位审核意见])
    block(width:483pt,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:false,{
      [　申请书所填写的内容是否属实；该项目负责人和参加者的政治业务素质是否适合承担本项目的研究工作；本单位能否提供完成本项目所需的时间和条件，是否同意承担本项目的管理任务和信誉保证。]
      v(184pt);align(right)[单 位 公 章　　　　　　　#linebreak()年　月　日　　　　　　　]
    })
  }
}
